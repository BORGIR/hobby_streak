import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'backend_features.dart';
import 'spark_tools.dart';
import 'game_config.dart';

Future<bool> hasHobbyAdminClaim() async {
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final result = await user.getIdTokenResult(true);
    return FirebaseAuth.instance.currentUser?.uid == user.uid &&
        result.claims?['admin'] == true;
  } catch (_) {
    return false;
  }
}

class HobbyAdminDashboard extends StatefulWidget {
  const HobbyAdminDashboard({super.key, required this.taskLabels});
  final Map<String, String> taskLabels;
  @override
  State<HobbyAdminDashboard> createState() => _HobbyAdminDashboardState();
}

class _HobbyAdminDashboardState extends State<HobbyAdminDashboard> {
  late final Future<bool> _allowed = hasHobbyAdminClaim();
  final _db = FirebaseFirestore.instance;
  final _search = TextEditingController();
  String _filter = '';
  bool _syncingAvatars = false;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _players =
      _db.collection('users').limit(100).snapshots();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Repair older opted-in summaries from the authoritative private profile.
  // Never create public entries for users who have not chosen to share them.
  Future<void> _syncSharedAvatars(List<String> uids) async {
    if (_syncingAvatars) return;
    setState(() => _syncingAvatars = true);
    var updated = 0;
    var failed = 0;
    try {
      if (!await hasHobbyAdminClaim()) {
        throw StateError('Admin access required.');
      }
      for (final uid in uids) {
        if (!mounted) break;
        try {
          final profile = _db.collection('users').doc(uid);
          final progress = profile.collection('progress').doc('current');
          final rank = _db.collection('leaderboard').doc(uid);
          final directory = _db.collection('playerDirectory').doc(uid);
          final changed = await _db.runTransaction<bool>((tx) async {
            final rankDoc = await tx.get(rank);
            final directoryDoc = await tx.get(directory);
            if (!rankDoc.exists && !directoryDoc.exists) return false;
            final p = (await tx.get(profile)).data();
            final g = (await tx.get(progress)).data();
            if (p == null || g == null || p['name'] is! String ||
                p['isFemale'] is! bool || g['xp'] is! int || g['streak'] is! int) {
              throw StateError('Profile or progress is incomplete.');
            }
            final name = p['name'] as String;
            final avatar = p['isFemale'] == true ? 'girl' : 'boy';
            final summary = <String, dynamic>{
              'name': name, 'avatar': avatar,
              'xp': g['xp'], 'streak': g['streak'],
              'updatedAt': FieldValue.serverTimestamp(),
            };
            bool differs(Map<String, dynamic>? old) => old == null ||
                old['name'] != name || old['avatar'] != avatar ||
                old['xp'] != g['xp'] || old['streak'] != g['streak'];
            final updateRank = rankDoc.exists && differs(rankDoc.data());
            final updateDirectory = directoryDoc.exists &&
                (differs(directoryDoc.data()) ||
                 directoryDoc.data()?['searchName'] != name.toLowerCase());
            if (updateRank) {
              tx.set(rank, summary);
            }
            if (updateDirectory) {
              tx.set(directory, {...summary, 'searchName': name.toLowerCase()});
            }
            return updateRank || updateDirectory;
          });
          if (changed) updated++;
        } catch (error) {
          failed++;
          debugPrint('Shared avatar sync failed for $uid: $error');
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Shared avatars: $updated updated, $failed failed. Other entries already current or not shared.'),
        ));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not refresh avatars. Verify admin access and try again.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _syncingAvatars = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('HobbyStreak Admin')),
    body: FutureBuilder<bool>(
      future: _allowed,
      builder: (context, access) {
        if (access.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (access.data != true) {
          return const Center(child: Text('Admin access required. Sign in again.'));
        }
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _players,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Cannot read players. Check admin claim and published Firestore rules.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data!.docs;
            final filtered = docs.where((d) {
              final name = (d.data()['name'] ?? '').toString().toLowerCase();
              return name.contains(_filter) || d.id.toLowerCase().contains(_filter);
            }).toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PLAYER MANAGEMENT', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('${docs.length} profiles loaded', style: Theme.of(context).textTheme.headlineSmall),
                    const Text('Manage saved profiles, XP, tokens and streaks. Up to 100 profiles are shown; this is not the total Authentication account count.'),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _syncingAvatars ? null : () =>
                          _syncSharedAvatars(docs.map((d) => d.id).toList()),
                      icon: const Icon(Icons.refresh),
                      label: Text(_syncingAvatars ? 'Refreshing avatars...' : 'Refresh shared avatars'),
                    ),
                    const Text('Repairs the existing Friends and leaderboard portraits for loaded profiles. Does not opt anyone in.'),
                    OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _TaskCatalogPage(labels: widget.taskLabels))),
                      icon: const Icon(Icons.list_alt), label: const Text('Manage randomized task catalog')), 
                    const Text('Enable or disable templates for future reveals. Existing assigned tasks stay unchanged.'),
                    OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GameConfigPage())),
                      icon: const Icon(Icons.settings), label: const Text('Game configuration')),
                    OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SparkMetricsPage())), icon: const Icon(Icons.analytics), label: const Text('Prototype monitoring')),
                  ],
                ))),
                const SizedBox(height: 12),
                TextField(controller: _search, decoration: const InputDecoration(
                  labelText: 'Search loaded players by name or UID', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                  onChanged: (v) => setState(() => _filter = v.trim().toLowerCase())),
                const SizedBox(height: 12),
                if (filtered.isEmpty) const Text('No matching profiles.'),
                for (final doc in filtered) Card(child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text((doc.data()['name'] ?? 'Player').toString()),
                  subtitle: Text(doc.id, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => _AdminPlayerPage(uid: doc.id, name: (doc.data()['name'] ?? 'Player').toString()),
                  )),
                )),
              ],
            );
          },
        );
      },
    ),
  );
}

class _AdminPlayerPage extends StatefulWidget {
  const _AdminPlayerPage({required this.uid, required this.name});
  final String uid;
  final String name;
  @override
  State<_AdminPlayerPage> createState() => _AdminPlayerPageState();
}

class _AdminPlayerPageState extends State<_AdminPlayerPage> {
  final _db = FirebaseFirestore.instance;
  late final _profile = _db.collection('users').doc(widget.uid);
  late final _progress = _profile.collection('progress').doc('current');
  late final _progressStream = _progress.snapshots();
  late final _control = _db.collection('accountControls').doc(widget.uid);
  late final _controlStream = _control.snapshots();
  late final _attempts = _profile.collection('verificationAttempts')
      .orderBy('createdAt', descending: true).limit(30).snapshots();
  late final _audit = _profile.collection('adminAdjustments')
      .orderBy('createdAt', descending: true).limit(20).snapshots();
  bool _busy = false;

  void _notice(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(Map<String, dynamic> old) async {
    if (_busy) return;
    final change = await showDialog<_RewardEdit>(context: context,
      builder: (_) => _RewardDialog(old: old));
    if (!mounted || change == null || _busy) return;
    setState(() => _busy = true);
    try {
      if (!await hasHobbyAdminClaim()) throw StateError('Admin access required.');
      final actor = FirebaseAuth.instance.currentUser;
      if (actor == null) throw StateError('Sign in again.');
      final publicRank = _db.collection('leaderboard').doc(widget.uid);
      final directory = _db.collection('playerDirectory').doc(widget.uid);
      final auditRef = _profile.collection('adminAdjustments').doc();
      await _db.runTransaction<void>((tx) async {
        final current = (await tx.get(_progress)).data();
        final profile = (await tx.get(_profile)).data();
        final rank = await tx.get(publicRank);
        final player = await tx.get(directory);
        if (current == null || profile == null) throw StateError('Player data is missing.');
        if (current['revision'] != old['revision']) {
          throw StateError('Progress changed. Reopen the editor and try again.');
        }
        final next = (current['revision'] as int) + 1;
        final timestamp = FieldValue.serverTimestamp();
        tx.update(_progress, <String, dynamic>{
          'xp': change.xp, 'tokens': change.tokens, 'streak': change.streak,
          'revision': next, 'updatedAt': timestamp,
        });
        final summary = <String, dynamic>{
          'name': profile['name'], 'xp': change.xp, 'streak': change.streak,
          'avatar': profile['isFemale'] == true ? 'girl' : 'boy',
          'updatedAt': timestamp,
        };
        if (rank.exists) {
          tx.set(publicRank, summary);
        }
        if (player.exists) {
          tx.set(directory, {
            ...summary,
            'searchName': (profile['name'] as String).toLowerCase(),
          });
        }
        tx.set(auditRef, <String, dynamic>{
          'adminUid': actor.uid, 'reason': change.reason,
          'oldXp': current['xp'], 'newXp': change.xp,
          'oldTokens': current['tokens'], 'newTokens': change.tokens,
          'oldStreak': current['streak'], 'newStreak': change.streak,
          'revision': next, 'createdAt': timestamp,
        });
      });
      _notice('Player rewards saved.');
    } catch (e) {
      _notice(e is StateError ? e.message.toString() : 'Could not confirm changes. Check rules, connection and current values before retrying.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setSuspended(bool value) async {
    if (_busy || FirebaseAuth.instance.currentUser?.uid == widget.uid) return;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(value ? 'Suspend player?' : 'Restore player access?'),
      content: Text(value ? 'Blocks gameplay writes and new evidence uploads. Does not delete the account or its progress.' : 'Allow this player to use the game again.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm'))],
    ));
    if (!mounted || confirmed != true || _busy) return;
    setState(() => _busy = true);
    try {
      if (!await hasHobbyAdminClaim()) throw StateError('Admin access required.');
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await _control.set({'suspended': value, 'reason': value ? 'Suspended by administrator' : 'Restored by administrator',
        'adminUid': uid, 'updatedAt': FieldValue.serverTimestamp()});
      _notice(value ? 'Player suspended.' : 'Player access restored.');
    } catch (e) { _notice('Account update failed: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  String _date(dynamic value) => value is Timestamp
      ? value.toDate().toLocal().toString().split('.').first : 'Pending';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.name)),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('UID: ${widget.uid}', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: _controlStream, builder: (context, snap) {
        if (snap.hasError) return const Text('Account controls unavailable.');
        if (!snap.hasData) return const LinearProgressIndicator();
        final suspended = snap.data!.data()?['suspended'] == true;
        return Card(child: ListTile(title: Text(suspended ? 'Suspended' : 'Active'),
          subtitle: const Text('Gameplay access; not Firebase Authentication deletion.'),
          trailing: OutlinedButton(onPressed: _busy || FirebaseAuth.instance.currentUser?.uid == widget.uid ? null : () => _setSuspended(!suspended), child: Text(suspended ? 'Restore' : 'Suspend'))));
      }),
      for (final activity in [true, false]) OutlinedButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HobbyHistoryPage(uid: widget.uid, activity: activity))), child: Text(activity ? 'View activity history' : 'View transaction history')),
      OutlinedButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HobbyEvidencePage(uid: widget.uid))), child: const Text('Review submitted evidence')),
      const SizedBox(height: 12),
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _progressStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Progress access denied or unavailable.');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!.data();
          if (data == null) return const Text('No progress yet. Ask the player to open the game first.');
          return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saved game progress', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('XP: ${data['xp']}'), Text('Tokens: ${data['tokens']}'),
              Text('Streak: ${data['streak']} days'), Text('Chests: ${data['availableChests']}'),
              Text('Halloween chests: ${data['halloweenChests'] ?? 0}'),
              Text('Christmas chests: ${data['christmasChests'] ?? 0}'),
              Text('Completed tasks: ${(data['completedTasks'] as List?)?.length ?? 0}/5'),
              Text('Revealed tasks: ${(data['dailyTasks'] as List?)?.length ?? (data['completedTasks'] as List?)?.length ?? 0}/5'),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: _busy || snapshot.data!.metadata.isFromCache || snapshot.data!.metadata.hasPendingWrites ? null : () => _edit(data),
                icon: const Icon(Icons.edit), label: Text(_busy ? 'Saving...' : 'Edit XP, tokens and streak')),
              const Text('Changes set the balance to the entered value, not an amount to add. Streaks still follow normal daily reset rules.'),
            ],
          )));
        },
      ),
      const SizedBox(height: 20),
      Text('Recent AI verification attempts', style: Theme.of(context).textTheme.titleLarge),
      const Text('Client-reported records; not proof of authenticity.'),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: _attempts,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Could not read verification attempts.');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const Text('No verification attempts.');
          return Column(children: [for (final doc in snapshot.data!.docs) ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(doc.data()['verdict'] == 'APPROVED' ? Icons.check_circle_outline : Icons.cancel_outlined),
            title: Text('${doc.data()['category']} — ${doc.data()['verdict']}'),
            subtitle: Text('${doc.data()['taskId'] ?? doc.data()['category']} · ${doc.data()['model']} · ${_date(doc.data()['createdAt'])}'),
          )]);
        }),
      const SizedBox(height: 20),
      Text('Recent admin adjustments', style: Theme.of(context).textTheme.titleLarge),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: _audit,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Could not read adjustment history.');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const Text('No admin adjustments yet.');
          return Column(children: [for (final doc in snapshot.data!.docs) ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text((doc.data()['reason'] ?? '').toString()),
            subtitle: Text('XP ${doc.data()['oldXp']} → ${doc.data()['newXp']} · Tokens ${doc.data()['oldTokens']} → ${doc.data()['newTokens']} · Streak ${doc.data()['oldStreak']} → ${doc.data()['newStreak']}\n${_date(doc.data()['createdAt'])} · ${doc.data()['adminUid']}'),
          )]);
        }),
    ]),
  );
}

class _RewardEdit {
  const _RewardEdit(this.xp, this.tokens, this.streak, this.reason);
  final int xp, tokens, streak;
  final String reason;
}

class _RewardDialog extends StatefulWidget {
  const _RewardDialog({required this.old});
  final Map<String, dynamic> old;
  @override
  State<_RewardDialog> createState() => _RewardDialogState();
}

class _RewardDialogState extends State<_RewardDialog> {
  late final _xp = TextEditingController(text: '${widget.old['xp']}');
  late final _tokens = TextEditingController(text: '${widget.old['tokens']}');
  late final _streak = TextEditingController(text: '${widget.old['streak']}');
  final _reason = TextEditingController();
  String? _error;
  @override
  void dispose() {
    _xp.dispose(); _tokens.dispose(); _streak.dispose(); _reason.dispose();
    super.dispose();
  }
  int? _number(String input) {
    final n = int.tryParse(input.trim());
    return n != null && n >= 0 && n <= 2147483647 ? n : null;
  }
  void _submit() {
    final xp = _number(_xp.text), tokens = _number(_tokens.text), streak = _number(_streak.text);
    final reason = _reason.text.trim();
    if (xp == null || tokens == null || streak == null || reason.isEmpty || reason.length > 200) {
      setState(() => _error = 'Enter valid nonnegative whole numbers and a reason (1–200 characters).');
      return;
    }
    if (xp == widget.old['xp'] && tokens == widget.old['tokens'] && streak == widget.old['streak']) {
      setState(() => _error = 'Change at least one value.');
      return;
    }
    Navigator.of(context).pop(_RewardEdit(xp, tokens, streak, reason));
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Set player rewards'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('These values replace the current balances.'),
      TextField(controller: _xp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total XP')),
      TextField(controller: _tokens, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Token balance')),
      TextField(controller: _streak, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current streak')),
      TextField(controller: _reason, maxLength: 200, decoration: const InputDecoration(labelText: 'Reason for adjustment')),
      if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ])),
    actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      FilledButton(onPressed: _submit, child: const Text('Save changes'))],
  );
}

class _TaskCatalogPage extends StatefulWidget {
  const _TaskCatalogPage({required this.labels});
  final Map<String, String> labels;
  @override
  State<_TaskCatalogPage> createState() => _TaskCatalogPageState();
}
class _TaskCatalogPageState extends State<_TaskCatalogPage> {
  final _ref = FirebaseFirestore.instance.collection('systemSettings').doc('taskCatalog');
  Set<String>? _disabled;
  bool _busy = false;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final doc = await _ref.get(const GetOptions(source: Source.server));
      if (mounted) setState(() { _disabled = Set<String>.from(doc.data()?['disabledIds'] as List? ?? const []); _error = null; });
    } catch (e) { if (mounted) setState(() => _error = 'Could not read task settings.'); }
  }
  Future<void> _save() async {
    if (_busy || _disabled == null) return;
    // Retain at least five templates per hobby, including single-hobby players.
    for (final group in ['writing_', 'drawing_', 'photo_', 'origami_']) {
      if (widget.labels.keys.where((id) => id.startsWith(group) && !_disabled!.contains(id)).length < 5) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Keep at least five enabled templates per hobby.'))); return;
      }
    }
    setState(() => _busy = true);
    try {
      if (!await hasHobbyAdminClaim()) throw StateError('Admin access required.');
      await _ref.set({'disabledIds': _disabled!.toList()..sort(), 'adminUid': FirebaseAuth.instance.currentUser!.uid, 'updatedAt': FieldValue.serverTimestamp()});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task catalog saved. Applies to new reveals.')));
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save: $e'))); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Task catalog'), actions: [TextButton(onPressed: _busy || _disabled == null ? null : _save, child: const Text('Save'))]),
    body: _error != null ? Center(child: TextButton(onPressed: _load, child: Text(_error!))) : _disabled == null ? const Center(child: CircularProgressIndicator()) : ListView(children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('Keep five or more tasks enabled per hobby. Already revealed tasks are unaffected.')),
      for (final entry in widget.labels.entries) SwitchListTile(title: Text(entry.value), subtitle: Text(entry.key), value: !_disabled!.contains(entry.key), onChanged: _busy ? null : (enabled) => setState(() { if (enabled) { _disabled!.remove(entry.key); } else { _disabled!.add(entry.key); } })),
    ]));
}
