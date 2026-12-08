import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

// Spark-compatible configuration. All clients can read; only custom-claim
// admins can write. This is not a trusted gameplay execution service.
class ConfigField {
  const ConfigField(this.key, this.label, this.defaultValue, this.min, this.max);
  final String key, label;
  final int defaultValue, min, max;
}

const configFields = <ConfigField>[
  ConfigField('normalChestPrice', 'Normal chest price', 100, 1, 1000000),
  ConfigField('halloweenChestPrice', 'Halloween chest price', 500, 1, 1000000),
  ConfigField('christmasChestPrice', 'Christmas chest price', 500, 1, 1000000),
  ConfigField('normalDuplicateValue', 'Normal duplicate exchange', 30, 0, 1000000),
  ConfigField('limitedDuplicateValue', 'Limited duplicate exchange', 200, 0, 1000000),
  ConfigField('dailyTaskLimit', 'Daily task limit', 5, 1, 5),
  ConfigField('taskTimeLimitMinutes', 'Task time limit (minutes)', 15, 1, 180),
  ConfigField('writingXp', 'Writing XP', 20, 1, 1000),
  ConfigField('otherXp', 'Other hobbies XP', 25, 1, 1000),
  ConfigField('onTimeCoins', 'On-time tokens', 5, 0, 1000),
  ConfigField('lateCoins', 'Late tokens', 2, 0, 1000),
  ConfigField('w_tokens_20', '20 tokens', 40, 0, 10000),
  ConfigField('w_tokens_100', '100 tokens', 25, 0, 10000),
  ConfigField('w_restore_1', '1 restore', 20, 0, 10000),
  ConfigField('w_chest_gold_m4a1', 'Gold M4A1', 10, 0, 10000),
  ConfigField('w_halloween_tokens_100', '100 tokens', 55, 0, 10000),
  ConfigField('w_halloween_tokens_250', '250 tokens', 25, 0, 10000),
  ConfigField('w_halloween_restore_3', '3 restores', 12, 0, 10000),
  ConfigField('w_halloween_knife', 'Halloween Knife', 1, 0, 10000),
  ConfigField('w_halloween_sword', 'Halloween Sword', 1, 0, 10000),
  ConfigField('w_halloween_axe', 'Halloween Axe', 1, 0, 10000),
  ConfigField('w_halloween_scythe', 'Halloween Scythe', 1, 0, 10000),
  ConfigField('w_halloween_ak47', 'Halloween AK-47', 1, 0, 10000),
  ConfigField('w_halloween_m4a1', 'Halloween M4A1', 1, 0, 10000),
  ConfigField('w_halloween_awp', 'Halloween AWP', 1, 0, 10000),
  ConfigField('w_halloween_shotgun', 'Halloween Shotgun', 1, 0, 10000),
  ConfigField('w_christmas_tokens_100', '100 tokens', 55, 0, 10000),
  ConfigField('w_christmas_tokens_250', '250 tokens', 25, 0, 10000),
  ConfigField('w_christmas_restore_3', '3 restores', 12, 0, 10000),
  ConfigField('w_christmas_knife', 'Christmas Knife', 1, 0, 10000),
  ConfigField('w_christmas_sword', 'Christmas Sword', 1, 0, 10000),
  ConfigField('w_christmas_axe', 'Christmas Axe', 1, 0, 10000),
  ConfigField('w_christmas_scythe', 'Christmas Scythe', 1, 0, 10000),
  ConfigField('w_christmas_ak47', 'Christmas AK-47', 1, 0, 10000),
  ConfigField('w_christmas_m4a1', 'Christmas M4A1', 1, 0, 10000),
  ConfigField('w_christmas_awp', 'Christmas AWP', 1, 0, 10000),
  ConfigField('w_christmas_shotgun', 'Christmas Shotgun', 1, 0, 10000),
];
const configWeightGroups = <String, List<String>>{
  'regular': ['w_tokens_20', 'w_tokens_100', 'w_restore_1', 'w_chest_gold_m4a1'],
  'halloween': ['w_halloween_tokens_100', 'w_halloween_tokens_250', 'w_halloween_restore_3', 'w_halloween_knife', 'w_halloween_sword', 'w_halloween_axe', 'w_halloween_scythe', 'w_halloween_ak47', 'w_halloween_m4a1', 'w_halloween_awp', 'w_halloween_shotgun'],
  'christmas': ['w_christmas_tokens_100', 'w_christmas_tokens_250', 'w_christmas_restore_3', 'w_christmas_knife', 'w_christmas_sword', 'w_christmas_axe', 'w_christmas_scythe', 'w_christmas_ak47', 'w_christmas_m4a1', 'w_christmas_awp', 'w_christmas_shotgun'],
};
const configFlags = ['halloweenEnabled', 'christmasEnabled'];

class GameConfig {
  GameConfig._(this.values);
  final Map<String, dynamic> values;
  static DocumentReference<Map<String, dynamic>> get ref =>
      FirebaseFirestore.instance.collection('gameConfig').doc('current');
  factory GameConfig.defaults() => GameConfig._(Map<String, dynamic>.unmodifiable({
    for (final field in configFields) field.key: field.defaultValue,
    for (final flag in configFlags) flag: true,
  }));
  factory GameConfig.fromData(Map<String, dynamic>? data) {
    if (data == null) {
      return GameConfig.defaults();
    }
    final values = <String, dynamic>{};
    for (final field in configFields) {
      final value = data[field.key];
      if (value is! int || value < field.min || value > field.max) {
        throw FormatException('Invalid setting: ${field.key}');
      }
      values[field.key] = value;
    }
    for (final flag in configFlags) {
      final value = data[flag];
      if (value is! bool) {
        throw FormatException('Invalid setting: $flag');
      }
      values[flag] = value;
    }
    if ((values['lateCoins'] as int) > (values['onTimeCoins'] as int)) {
      throw const FormatException('Late reward must not exceed on-time reward.');
    }
    for (final group in configWeightGroups.values) {
      if (group.every((key) => values[key] == 0)) {
        throw const FormatException('Each chest must have a positive reward weight.');
      }
    }
    return GameConfig._(Map<String, dynamic>.unmodifiable(values));
  }
  bool sameAs(GameConfig other) => values.entries.every((entry) =>
      other.values[entry.key] == entry.value);
  int number(String key) => values[key] as int;
  int price(String chest) => number(chest == 'regular' ? 'normalChestPrice' : '${chest}ChestPrice');
  bool enabled(String chest) => chest == 'regular' || values['${chest}Enabled'] == true;
  int weight(String prizeId) => number('w_$prizeId');
  int xpFor(String category) => number(category == 'Writing' ? 'writingXp' : 'otherXp');
  static Future<GameConfig> fetch() async => GameConfig.fromData(
      (await ref.get(const GetOptions(source: Source.server))).data());
}

class GameConfigPage extends StatefulWidget {
  const GameConfigPage({super.key});
  @override
  State<GameConfigPage> createState() => _GameConfigPageState();
}

class _GameConfigPageState extends State<GameConfigPage> {
  final _form = GlobalKey<FormState>();
  final _controllers = {for (final field in configFields) field.key: TextEditingController()};
  final _flags = <String, bool>{};
  bool _busy = true;
  bool _loaded = false;
  Object? _version;
  bool _existed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }
  @override
  void dispose() {
    for (final controller in _controllers.values) { controller.dispose(); }
    super.dispose();
  }
  void _fill(GameConfig config) {
    for (final field in configFields) {
      _controllers[field.key]!.text = config.number(field.key).toString();
    }
    for (final flag in configFlags) { _flags[flag] = config.values[flag] as bool; }
  }
  Future<void> _load() async {
    setState(() { _busy = true; _error = null; });
    try {
      final snapshot = await GameConfig.ref.get(const GetOptions(source: Source.server));
      final config = GameConfig.fromData(snapshot.data());
      if (!mounted) return;
      setState(() {
        _fill(config);
        _version = snapshot.data()?['updatedAt'];
        _existed = snapshot.exists;
        _loaded = true;
      });
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not load configuration: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  Future<void> _save() async {
    if (_busy || !_loaded || _form.currentState?.validate() != true) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() { _busy = true; _error = null; });
    try {
      final config = GameConfig.fromData({
        for (final field in configFields) field.key: int.parse(_controllers[field.key]!.text.trim()),
        ..._flags,
      });
      final token = await user.getIdTokenResult(true);
      if (token.claims?['admin'] != true || FirebaseAuth.instance.currentUser?.uid != user.uid) {
        throw StateError('Admin access required.');
      }
      await FirebaseFirestore.instance.runTransaction<void>((transaction) async {
        final snapshot = await transaction.get(GameConfig.ref);
        if (snapshot.exists != _existed || snapshot.data()?['updatedAt'] != _version) {
          throw StateError('Settings changed elsewhere. Reload before saving.');
        }
        transaction.set(GameConfig.ref, {...config.values,
          'adminUid': user.uid, 'updatedAt': FieldValue.serverTimestamp()});
      });
      if (!mounted) return;
      await _load();
      if (mounted && _error == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Game configuration saved.')));
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not save: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  Widget _field(ConfigField field) {
    final controller = _controllers[field.key]!;
    String? odds;
    if (field.key.startsWith('w_')) {
      final group = configWeightGroups.values.firstWhere((keys) => keys.contains(field.key));
      final total = group.fold<int>(0, (acc, key) => acc + (int.tryParse(_controllers[key]!.text) ?? 0));
      final value = int.tryParse(controller.text) ?? 0;
      odds = total > 0 ? '${(100 * value / total).toStringAsFixed(2)}% chance' : 'No positive weight';
    }
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(
      controller: controller, enabled: !_busy,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: field.label, helperText: odds,
        border: const OutlineInputBorder()),
      validator: (text) {
        final value = int.tryParse(text?.trim() ?? '');
        return value == null || value < field.min || value > field.max
          ? 'Enter ${field.min}–${field.max}' : null;
      },
      onChanged: (_) => setState(() {}),
    ));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Game configuration'), actions: [
      IconButton(tooltip: 'Reload', onPressed: _busy ? null : _load, icon: const Icon(Icons.refresh)),
    ]),
    body: !_loaded ? Center(child: _busy ? const CircularProgressIndicator() : Text(_error ?? 'Configuration unavailable')) :
      Form(key: _form, child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Changes apply to new purchases, exchanges, chest draws and task reveals. A daily goal locks on the first reveal; assigned task rewards and deadlines stay fixed.'),
        const SizedBox(height: 12),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 12),
        Text('Economy and daily tasks', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final field in configFields.where((f) => !f.key.startsWith('w_'))) _field(field),
        for (final flag in configFlags) SwitchListTile(
          title: Text(flag == 'halloweenEnabled' ? 'Halloween chest available in Shop' : 'Christmas chest available in Shop'),
          value: _flags[flag] ?? true,
          onChanged: _busy ? null : (value) => setState(() => _flags[flag] = value),
        ),
        const Text('Reward weights are normalized to 100%. Weight 0 disables a reward. At least one reward per chest must have positive weight. Previously purchased chests remain openable.'),
        for (final entry in configWeightGroups.entries) ...[
          const SizedBox(height: 18),
          Text('${entry.key == 'regular' ? 'Normal' : entry.key == 'halloween' ? 'Halloween' : 'Christmas'} chest odds', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final key in entry.value) _field(configFields.firstWhere((field) => field.key == key)),
        ],
        OutlinedButton(onPressed: _busy ? null : () => setState(() => _fill(GameConfig.defaults())), child: const Text('Restore default values (not saved yet)')),
        const SizedBox(height: 8),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Save configuration')),
        const SizedBox(height: 24),
      ])),
  );
}
