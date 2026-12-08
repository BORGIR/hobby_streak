import 'dart:typed_data';
import 'package:camera/camera.dart' show XFile;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform, debugPrint;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

const cloudEvidenceEnabled = bool.fromEnvironment('CLOUD_EVIDENCE_ENABLED');
const _photoLimit = 8 * 1024 * 1024;

// No public download URLs. Store object paths only; storage rules authorize reads.
Future<Map<String, dynamic>> uploadEvidence(String uid, String attemptId,
    XFile photo) async {
  var photoPath = '';
  var failed = false;
  Future<String> upload(XFile file) async {
    final length = await file.length();
    if (length <= 0 || length > _photoLimit) {
      throw StateError('Evidence file is too large or empty.');
    }
    final bytes = await file.readAsBytes();
    if (bytes.length != length) throw StateError('Evidence length changed.');
    String mime;
    if (bytes.length >= 3 && bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255) {
      mime = 'image/jpeg';
    } else if (bytes.length >= 8 && bytes[0] == 137 && bytes[1] == 80 && bytes[2] == 78 && bytes[3] == 71) {
      mime = 'image/png';
    } else if (bytes.length >= 12 && String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' && String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      mime = 'image/webp';
    } else {
      throw StateError('Unsupported image.');
    }
    if (FirebaseAuth.instance.currentUser?.uid != uid) throw StateError('Account changed.');
    final path = 'evidence/$uid/$attemptId/photo';
    final task = FirebaseStorage.instance.ref(path).putData(bytes, SettableMetadata(contentType: mime));
    try {
      await task.timeout(const Duration(seconds: 90));
    } catch (_) {
      try { await task.cancel(); } catch (_) {}
      rethrow;
    }
    return path;
  }
  try { photoPath = await upload(photo); } catch (e) {
    failed = true;
    debugPrint('Photo evidence storage failed: $e');
  }
  // Empty legacy field keeps the existing deployed Firestore rules compatible.
  return {'photoPath': photoPath, 'videoPath': '',
    'mediaStatus': failed ? 'failed' : 'saved'};
}

String historyDate(dynamic value) => value is Timestamp
    ? value.toDate().toLocal().toString().split('.').first : 'Pending server time';
String _delta(dynamic value) => value is int && value > 0 ? '+$value' : '${value ?? 0}';

class HobbyHistoryPage extends StatelessWidget {
  const HobbyHistoryPage({super.key, required this.uid, required this.activity});
  final String uid;
  final bool activity;
  @override
  Widget build(BuildContext context) {
    final profile = FirebaseFirestore.instance.collection('users').doc(uid);
    return Scaffold(appBar: AppBar(title: Text(activity ? 'Activity history' : 'Transaction history')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: profile.collection(activity ? 'activityHistory' : 'transactions')
          .orderBy('createdAt', descending: true).limit(100).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('History unavailable. Check connection and permissions.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text('Latest 100 records. History starts with this update.', style: Theme.of(context).textTheme.bodySmall),
            if (activity) OutlinedButton.icon(icon: const Icon(Icons.photo_library_outlined), label: const Text('Submitted evidence and AI attempts'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HobbyEvidencePage(uid: uid)))),
            if (docs.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No records yet.'))),
            for (final doc in docs) Card(child: ListTile(
              leading: Icon(activity ? Icons.check_circle_outline : Icons.receipt_long),
              title: Text('${doc.data()['label']}'),
              subtitle: Text('${doc.data()['kind']} · ×${doc.data()['quantity']}\n'
                '${_delta(doc.data()['coinDelta'])} coins · ${_delta(doc.data()['xpDelta'])} XP · ${_delta(doc.data()['restoreDelta'])} restores\n'
                'Chests: ${_delta(doc.data()['regularChestDelta'])} regular · ${_delta(doc.data()['halloweenChestDelta'])} Halloween · ${_delta(doc.data()['christmasChestDelta'])} Christmas\n'
                '${activity ? (doc.data()['late'] == true ? 'Late · ' : 'On time · ') : ''}${historyDate(doc.data()['createdAt'])}'),
              trailing: activity ? const Icon(Icons.chevron_right) : null,
              onTap: activity ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HobbyEvidencePage(uid: uid, attemptId: doc.data()['attemptId'] as String?))) : null,
            )),
          ]);
        },
      ),
    );
  }
}

class HobbyEvidencePage extends StatelessWidget {
  const HobbyEvidencePage({super.key, required this.uid, this.attemptId});
  final String uid;
  final String? attemptId;
  Widget _row(BuildContext context, Map<String, dynamic> data) => Card(child: ListTile(
    leading: Icon(data['verdict'] == 'APPROVED' ? Icons.check_circle_outline : Icons.cancel_outlined),
    title: Text('${data['taskId'] ?? data['category']} · ${data['verdict']}'),
    subtitle: Text('${historyDate(data['createdAt'])}\nMedia: ${data['mediaStatus'] ?? 'not_saved'}${(data['videoPath'] as String? ?? '').isNotEmpty ? ' · video stored' : ''}'),
    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _EvidenceDetail(data: data))),
  ));
  @override
  Widget build(BuildContext context) {
    final attempts = FirebaseFirestore.instance.collection('users').doc(uid).collection('verificationAttempts');
    final id = attemptId;
    return Scaffold(appBar: AppBar(title: const Text('Submitted evidence')),
      body: id != null ? StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: attempts.doc(id).snapshots(), builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Evidence unavailable.'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!.data();
          return data == null ? const Center(child: Text('Attempt not found.')) : ListView(children: [_row(context, data)]);
        }) : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: attempts.orderBy('createdAt', descending: true).limit(100).snapshots(),
          builder: (context, snap) {
            if (snap.hasError) return const Center(child: Text('Evidence unavailable.'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            if (snap.data!.docs.isEmpty) return const Center(child: Text('No submitted evidence yet.'));
            return ListView(children: [for (final doc in snap.data!.docs) _row(context, doc.data())]);
          }),
    );
  }
}

class _EvidenceDetail extends StatefulWidget {
  const _EvidenceDetail({required this.data});
  final Map<String, dynamic> data;
  @override
  State<_EvidenceDetail> createState() => _EvidenceDetailState();
}
class _EvidenceDetailState extends State<_EvidenceDetail> {
  Future<Uint8List?>? _photo;
  @override
  Widget build(BuildContext context) {
    final photo = widget.data['photoPath'] as String? ?? '';
    final video = widget.data['videoPath'] as String? ?? '';
    return Scaffold(appBar: AppBar(title: const Text('Evidence details')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('AI decision: ${widget.data['verdict']}'),
      const Text('Client-reported AI result; does not prove authorship.'),
      if (photo.isNotEmpty) ...[
        SelectableText(photo),
        OutlinedButton(onPressed: () => setState(() { _photo = FirebaseStorage.instance.ref(photo).getData(_photoLimit); }), child: const Text('View private photo')),
        if (_photo != null) FutureBuilder<Uint8List?>(future: _photo, builder: (context, snap) {
          if (snap.hasError) return const Text('Photo unavailable. Check storage access.');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return Image.memory(snap.data!, errorBuilder: (_, _, _) => const Text('Invalid image.'));
        }),
      ],
      if (video.isNotEmpty) ...[const Text('Video saved in private storage. Admin can inspect it in the Firebase Storage console. In-app video playback is not included.'), SelectableText(video)],
      if (photo.isEmpty && video.isEmpty) const Text('No media stored for this attempt.'),
    ]));
  }
}

// Device-local opt-in. Android scheduling is deliberately approximate, not FCM.
class HobbyReminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static const _id = 9301;
  static bool _initialized = false;
  static String _key(String uid) => 'hobby_reminder_$uid';
  static Future<void> _init() async {
    if (_initialized || !supported) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    _initialized = true;
  }
  static Future<bool> enabled(String uid) async => (await SharedPreferences.getInstance()).getBool(_key(uid)) ?? false;
  static Future<void> cancel() async {
    if (!supported) return;
    try { await _init(); await _plugin.cancel(_id); } catch (e) { debugPrint('Reminder cancel: $e'); }
  }
  static Future<void> resume(String uid) async {
    if (!supported) return;
    try { if (await enabled(uid) && FirebaseAuth.instance.currentUser?.uid == uid) { await _schedule(); } } catch (e) { debugPrint('Reminder resume: $e'); }
  }
  static Future<void> _schedule() async {
    await _init();
    final now = DateTime.now().toUtc();
    final pht = now.add(const Duration(hours: 8));
    // 19:00 PHT = 11:00 UTC, including when the device uses another zone.
    var next = DateTime.utc(pht.year, pht.month, pht.day, 11);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(_id, 'HobbyStreak daily reminder', 'Check today’s tasks and keep your streak going!',
      tz.TZDateTime.from(next.toUtc(), tz.UTC), const NotificationDetails(android: AndroidNotificationDetails('daily_hobby', 'Daily hobby reminders', channelDescription: 'Optional daily task reminders')),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time);
  }
  static Future<void> setEnabled(String uid, bool value) async {
    if (!supported) return;
    final prefs = await SharedPreferences.getInstance();
    if (!value) { await cancel(); await prefs.setBool(_key(uid), false); return; }
    await _init();
    final granted = await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    if (granted == false) throw StateError('Notification permission denied.');
    await _schedule();
    await prefs.setBool(_key(uid), true);
  }
}

class HobbyReminderPage extends StatefulWidget {
  const HobbyReminderPage({super.key, required this.uid});
  final String uid;
  @override
  State<HobbyReminderPage> createState() => _HobbyReminderPageState();
}
class _HobbyReminderPageState extends State<HobbyReminderPage> {
  bool? _enabled;
  bool _busy = false;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { final value = await HobbyReminders.enabled(widget.uid); if (mounted) setState(() => _enabled = value); }
    catch (_) { if (mounted) setState(() => _enabled = false); }
  }
  Future<void> _change(bool value) async {
    setState(() => _busy = true);
    try { await HobbyReminders.setEnabled(widget.uid, value); if (mounted) setState(() => _enabled = value); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not update reminder: $e'))); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Notifications')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const ListTile(title: Text('In-app task reminders'), subtitle: Text('Daily streak reminder and a warning when a revealed task has one minute left.')),
    SwitchListTile(title: const Text('Android daily reminder'), subtitle: Text(HobbyReminders.supported ? 'Around 7 PM Philippine time. May be delayed by Android; repeats even when tasks are already done.' : 'Available on Android. Web supports in-app reminders only.'), value: _enabled ?? false, onChanged: !HobbyReminders.supported || _enabled == null || _busy ? null : _change),
  ]));
}
