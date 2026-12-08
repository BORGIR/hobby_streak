import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

class SparkAccountPage extends StatefulWidget {
  const SparkAccountPage({super.key});
  @override
  State<SparkAccountPage> createState() => _SparkAccountPageState();
}
class _SparkAccountPageState extends State<SparkAccountPage> {
  bool busy = false;
  void notice(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
  Future<void> run(Future<void> Function(User) operation) async {
    final user = FirebaseAuth.instance.currentUser;
    if (busy || user == null) return;
    setState(() => busy = true);
    try { await operation(user); }
    on FirebaseAuthException catch (e) { notice(e.message ?? e.code); }
    catch (_) { notice('Account request failed. Please try again.'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> changePassword() async {
    var current = '', next = '', confirm = '';
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Change password'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(obscureText: true, onChanged: (v) => current = v, decoration: const InputDecoration(labelText: 'Current password')),
        TextField(obscureText: true, onChanged: (v) => next = v, decoration: const InputDecoration(labelText: 'New password')),
        TextField(obscureText: true, onChanged: (v) => confirm = v, decoration: const InputDecoration(labelText: 'Confirm password')),
      ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Change'))],
    ));
    if (ok != true || !mounted) return;
    if (current.isEmpty || next.length < 6 || next != confirm) { notice('Check the passwords and confirmation.'); return; }
    await run((u) async {
      await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: current));
      await u.updatePassword(next);
      notice('Password changed.');
    });
  }
  @override
  Widget build(BuildContext context) {
    final u = FirebaseAuth.instance.currentUser;
    return Scaffold(appBar: AppBar(title: const Text('Account security')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(u?.email ?? ''), Text(u?.emailVerified == true ? 'Email verified' : 'Email not verified'),
      const Text('Email verification is optional for this school prototype.'),
      OutlinedButton(onPressed: busy || u == null || u.emailVerified ? null : () => run((u) async { await u.sendEmailVerification(); notice('Verification link sent.'); }), child: const Text('Send verification email')),
      OutlinedButton(onPressed: busy || u == null ? null : () => run((u) async { await u.reload(); notice('Verification status refreshed.'); }), child: const Text('Refresh verification status')),
      OutlinedButton(onPressed: busy || u == null ? null : changePassword, child: const Text('Change password')),
      OutlinedButton(onPressed: busy || u == null ? null : () => run((u) async { await FirebaseAuth.instance.sendPasswordResetEmail(email: u.email!); notice('Password reset link requested.'); }), child: const Text('Send password reset email')),
      if (busy) const Center(child: CircularProgressIndicator()),
      const Text('Permanent account and data deletion must be handled by the project administrator. Do not delete only the login account and leave private data behind.'),
    ]));
  }
}

// Bounded, on-demand prototype analytics. Existing histories are client-reported.
class SparkMetricsPage extends StatefulWidget {
  const SparkMetricsPage({super.key});
  @override
  State<SparkMetricsPage> createState() => _SparkMetricsPageState();
}
class _SparkMetricsPageState extends State<SparkMetricsPage> {
  bool busy = false;
  String? error;
  Map<String, int>? stats;
  Map<String, int> hobbies = {}, drops = {};
  bool truncated = false;
  Future<void> load() async {
    if (busy) return;
    setState(() { busy = true; error = null; });
    try {
      final claim = await FirebaseAuth.instance.currentUser?.getIdTokenResult(true);
      if (claim?.claims?['admin'] != true) throw StateError('Admin access required.');
      final db = FirebaseFirestore.instance;
      final now = DateTime.now().toUtc().add(const Duration(hours: 8));
      final start = DateTime.utc(now.year, now.month, now.day).subtract(const Duration(hours: 8));
      final end = start.add(const Duration(days: 1));
      final players = await db.collection('users').limit(31).get(const GetOptions(source: Source.server));
      final sample = players.docs.take(30);
      final s = <String,int>{'Profiles scanned': 0, 'Active in recorded gameplay today': 0, 'Tasks completed today': 0, 'Tokens generated today': 0, 'Tokens spent today': 0, 'Chests opened today': 0, 'Chest rewards collected today': 0, 'Skin rewards collected today': 0, 'AI decisions recorded today': 0, 'AI approved today': 0, 'AI rejected today': 0};
      final h = <String,int>{}, d = <String,int>{};
      var capped = players.docs.length > 30;
      void add(String key, [int amount = 1]) { s[key] = (s[key] ?? 0) + amount; }
      for (final p in sample) {
        if (!mounted) return;
        add('Profiles scanned');
        for (final hobby in (p.data()['hobbies'] as List? ?? [])) { final key = '$hobby'; h[key] = (h[key] ?? 0) + 1; }
        var active = false;
        for (final name in ['activityHistory', 'transactions', 'verificationAttempts']) {
          final records = await p.reference.collection(name).where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start)).where('createdAt', isLessThan: Timestamp.fromDate(end)).limit(31).get(const GetOptions(source: Source.server));
          if (records.docs.length > 30) capped = true;
          for (final record in records.docs.take(30)) {
            active = true;
            final r = record.data();
            if (name == 'verificationAttempts') {
              add('AI decisions recorded today');
              if (r['verdict'] == 'APPROVED') add('AI approved today');
              if (r['verdict'] == 'REJECTED') add('AI rejected today');
              continue;
            }
            final delta = (r['coinDelta'] as num?)?.toInt() ?? 0;
            if (delta > 0) add('Tokens generated today', delta);
            if (delta < 0) add('Tokens spent today', -delta);
            if (name == 'activityHistory') add('Tasks completed today');
            if (r['kind'] == 'chest_open') add('Chests opened today');
            if (r['kind'] == 'chest_reward') {
              add('Chest rewards collected today');
              final id = '${r['itemId']}';
              d[id] = (d[id] ?? 0) + 1;
              if (!id.contains('tokens_') && !id.contains('restore_')) add('Skin rewards collected today');
            }
          }
        }
        if (active) add('Active in recorded gameplay today');
      }
      if (mounted) setState(() { stats = s; hobbies = h; drops = d; truncated = capped; });
    } catch (e) { if (mounted) setState(() => error = 'Could not load metrics: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Prototype monitoring')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Philippine day. On-demand sample: up to 30 profiles and 30 records per collection per profile. Counts are client-reported, not trusted anti-cheat or provider billing metrics. Active means recorded gameplay, not login. Only collected rewards are counted.'),
    FilledButton(onPressed: busy ? null : load, child: const Text('Load / refresh sample')),
    if (busy) const Center(child: CircularProgressIndicator()),
    if (error != null) Text(error!),
    if (stats != null) ...[
      if (truncated) const Text('Sample capped: totals are incomplete.'),
      for (final e in stats!.entries) ListTile(title: Text(e.key), trailing: Text('${e.value}')),
      const Divider(), const Text('Selected hobbies in sample'),
      for (final e in hobbies.entries) ListTile(title: Text(e.key), trailing: Text('${e.value}')),
      const Divider(), const Text('Collected reward counts (not configured drop odds)'),
      for (final e in drops.entries) ListTile(title: Text(e.key), trailing: Text('${e.value}')),
    ],
  ]));
}
