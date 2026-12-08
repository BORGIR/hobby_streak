import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const HobbyStreakApp());
}
const String chestAssetPath = 'assets/images/chest.png';
const String coinAssetPath = 'assets/images/coin.png';
const Color bgColor = Color(0xFF11131C);
const Color cardColor = Color(0xFF202331);
const Color purple = Color(0xFF9B87FF);
const Color green = Color(0xFF77E0A0);
const Color homeInk = Color(0xFF21150E);

class HobbyStreakApp extends StatelessWidget {
  const HobbyStreakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HobbyStreak',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HobbyOnboarding(),
    );
  }
}

class HobbyTask {
  HobbyTask({
    required this.title,
    required this.category,
    required this.xp,
    this.completed = false,
    this.chestAwarded = false,
    this.evidencePath,
  });

  final String title;
  final String category;
  final int xp;
  bool completed;
  bool chestAwarded;
  String? evidencePath;
}


class WeaponItem {
  const WeaponItem({
    required this.id,
    required this.name,
    required this.typeLabel,
    required this.filterCategory,
    required this.assetPath,
  });

  final String id;
  final String name;
  final String typeLabel;
  final String filterCategory;
  final String assetPath;
}

class WeaponSkin {
  const WeaponSkin({
    required this.id,
    required this.name,
    required this.weaponId,
    required this.weaponName,
    required this.typeLabel,
    required this.filterCategory,
    required this.rarity,
    required this.price,
    required this.assetPath,
    this.featured = false,
  });

  final String id;
  final String name;
  final String weaponId;
  final String weaponName;
  final String typeLabel;
  final String filterCategory;
  final String rarity;
  final int price;
  final String assetPath;
  final bool featured;
}
enum ChestPrizeKind {
  tokens,
  restore,
  weaponSkin,
}

class ChestPrize {
  const ChestPrize({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.amount,
    required this.assetPath,
    required this.weight,
    this.weaponSkinId,
  });

  final String id;
  final String title;
  final String subtitle;
  final ChestPrizeKind kind;
  final int amount;
  final String assetPath;
  final int weight;
  final String? weaponSkinId;

  String get description {
    switch (kind) {
      case ChestPrizeKind.tokens:
        return '$amount Tokens';
      case ChestPrizeKind.restore:
        return '$amount Restore';
      case ChestPrizeKind.weaponSkin:
        return title;
    }
  }
}
const List<WeaponItem> shopBaseWeapons = [
  WeaponItem(
    id: 'knife',
    name: 'Knife',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    assetPath: 'assets/images/weapons/knife.png',
  ),
  WeaponItem(
    id: 'sword',
    name: 'Sword',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    assetPath: 'assets/images/weapons/sword.png',
  ),
  WeaponItem(
    id: 'axe',
    name: 'Axe',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    assetPath: 'assets/images/weapons/axe.png',
  ),
  WeaponItem(
    id: 'scythe',
    name: 'Scythe',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    assetPath: 'assets/images/weapons/scythe.png',
  ),
  WeaponItem(
    id: 'ak47',
    name: 'AK-47',
    typeLabel: 'Rifle',
    filterCategory: 'Guns',
    assetPath: 'assets/images/weapons/ak47.png',
  ),
  WeaponItem(
    id: 'm4a1',
    name: 'M4A1',
    typeLabel: 'Rifle',
    filterCategory: 'Guns',
    assetPath: 'assets/images/weapons/m4a1.png',
  ),
  WeaponItem(
    id: 'awp',
    name: 'AWP',
    typeLabel: 'Sniper',
    filterCategory: 'Sniper',
    assetPath: 'assets/images/weapons/awp.png',
  ),
  WeaponItem(
    id: 'shotgun',
    name: 'Shotgun',
    typeLabel: 'Shotgun',
    filterCategory: 'Guns',
    assetPath: 'assets/images/weapons/shotgun.png',
  ),
];

const List<WeaponSkin> weaponSkins = [
  WeaponSkin(
    id: 'gold_ak47',
    name: 'Gold AK-47',
    weaponId: 'ak47',
    weaponName: 'AK-47',
    typeLabel: 'Rifle',
    filterCategory: 'Guns',
    rarity: 'Legendary',
    price: 250,
    assetPath: 'assets/images/weapons/gold_ak47.png',
    featured: true,
  ),
  WeaponSkin(
    id: 'gold_m4a1',
    name: 'Gold M4A1',
    weaponId: 'm4a1',
    weaponName: 'M4A1',
    typeLabel: 'Rifle',
    filterCategory: 'Guns',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_m4a1.png',
  ),
  WeaponSkin(
    id: 'gold_awp',
    name: 'Gold AWP',
    weaponId: 'awp',
    weaponName: 'AWP',
    typeLabel: 'Sniper',
    filterCategory: 'Sniper',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_awp.png',
  ),
  WeaponSkin(
    id: 'gold_shotgun',
    name: 'Gold Shotgun',
    weaponId: 'shotgun',
    weaponName: 'Shotgun',
    typeLabel: 'Shotgun',
    filterCategory: 'Guns',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_shotgun.png',
  ),
  WeaponSkin(
    id: 'gold_sword',
    name: 'Gold Sword',
    weaponId: 'sword',
    weaponName: 'Sword',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_sword.png',
  ),
  WeaponSkin(
    id: 'gold_axe',
    name: 'Gold Axe',
    weaponId: 'axe',
    weaponName: 'Axe',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_axe.png',
  ),
  WeaponSkin(
    id: 'gold_scythe',
    name: 'Gold Scythe',
    weaponId: 'scythe',
    weaponName: 'Scythe',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_scythe.png',
  ),
  WeaponSkin(
    id: 'gold_knife',
    name: 'Gold Knife',
    weaponId: 'knife',
    weaponName: 'Knife',
    typeLabel: 'Melee',
    filterCategory: 'Melee',
    rarity: 'Legendary',
    price: 200,
    assetPath: 'assets/images/weapons/gold_knife.png',
  ),
];
class TaskCameraPage extends StatefulWidget {
  const TaskCameraPage({
    super.key,
    required this.taskTitle,
  });

  final String taskTitle;

  @override
  State<TaskCameraPage> createState() => _TaskCameraPageState();
}

class _TaskCameraPageState extends State<TaskCameraPage> {
  CameraController? _controller;
  XFile? _capturedPhoto;
  bool _isInitializingCamera = true;
  bool _isTakingPicture = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (mounted && _cameraError != null) {
      setState(() {
        _cameraError = null;
        _isInitializingCamera = true;
      });
    }

    CameraController? createdController;

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw StateError('No camera is available on this device.');
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      createdController = cameraController;
      await cameraController.initialize();

      if (!mounted) {
        await cameraController.dispose();
        return;
      }

      setState(() {
        _controller = cameraController;
        _cameraError = null;
        _isInitializingCamera = false;
      });
    } catch (error) {
      if (createdController != null) {
        await createdController.dispose();
      }

      if (!mounted) return;

      setState(() {
        _cameraError =
            'The camera could not open. Check camera permission and try again.';
        _isInitializingCamera = false;
      });

      debugPrint('Camera initialization failed: $error');
    }
  }

  Future<void> _takePicture() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isTakingPicture) {
      return;
    }

    setState(() {
      _isTakingPicture = true;
    });

    try {
      final photo = await controller.takePicture();

      if (!mounted) return;

      setState(() {
        _capturedPhoto = photo;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not take the photo. Please try again.'),
        ),
      );

      debugPrint('Taking photo failed: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }

  void _retakePhoto() {
    setState(() {
      _capturedPhoto = null;
    });
  }

  void _submitPhoto() {
    final photo = _capturedPhoto;
    if (photo == null) return;

    Navigator.of(context).pop<XFile>(photo);
  }

  Widget _buildCaptureControls() {
    final canCapture =
        _controller?.value.isInitialized == true && !_isTakingPicture;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Take a photo of your task',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: canCapture ? () => _takePicture() : null,
            child: Container(
              width: 76,
              height: 76,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Center(
                child: _isTakingPicture
                    ? const SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: _retakePhoto,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                child: const Text('Retake'),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _submitPhoto,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF14B8A6),
                  foregroundColor: Colors.black,
                ),
                child: const Text('Submit'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final photo = _capturedPhoto;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo == null ? 'Capture task' : 'Review photo',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.taskTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (photo != null)
                        Image.file(
                          File(photo.path),
                          fit: BoxFit.cover,
                        )
                      else if (_cameraError != null)
                        ColoredBox(
                          color: const Color(0xFF171717),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white70,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _cameraError!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: () => _initializeCamera(),
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Try again'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else if (_isInitializingCamera ||
                          controller == null ||
                          !controller.value.isInitialized)
                        const ColoredBox(
                          color: Color(0xFF171717),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: purple,
                            ),
                          ),
                        )
                      else
                        Center(
                          child: CameraPreview(controller),
                        ),
                      if (photo == null &&
                          controller?.value.isInitialized == true)
                        const IgnorePointer(
                          child: CustomPaint(
                            painter: _CameraCornerFramePainter(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (photo == null)
              _buildCaptureControls()
            else
              _buildReviewButtons(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class _CameraCornerFramePainter extends CustomPainter {
  const _CameraCornerFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 18.0;
    const cornerLength = 40.0;

    final right = size.width - inset;
    final bottom = size.height - inset;

    final path = Path()
      ..moveTo(inset + cornerLength, inset)
      ..lineTo(inset, inset)
      ..lineTo(inset, inset + cornerLength)
      ..moveTo(right - cornerLength, inset)
      ..lineTo(right, inset)
      ..lineTo(right, inset + cornerLength)
      ..moveTo(inset, bottom - cornerLength)
      ..lineTo(inset, bottom)
      ..lineTo(inset + cornerLength, bottom)
      ..moveTo(right - cornerLength, bottom)
      ..lineTo(right, bottom)
      ..lineTo(right, bottom - cornerLength);

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CameraCornerFramePainter oldDelegate) {
    return false;
  }
}
class HobbyHomePage extends StatefulWidget {
   const HobbyHomePage({
    super.key,
    this.initialName = 'Player',
    this.initialIsFemale = false,
    this.initialHobbies = const <String>['Writing'],
  });

  final String initialName;
  final bool initialIsFemale;
  final List<String> initialHobbies;

  @override
  State<HobbyHomePage> createState() => _HobbyHomePageState();
}

class _HobbyHomePageState extends State<HobbyHomePage> {
  int selectedTab = 0;

  // Fresh-account starting values.
  int xp = 0;
  int tokens = 0;
  int streak = 0;
  int restoresLeft = 0;
int availableChests = 0;
bool showChestScreen = false;
bool isOpeningChest = false;
bool showProfileScreen = false;
String friendSearchQuery = '';
bool showBenRequest = true;

final List<FriendEntry> friendList = <FriendEntry>[
  FriendEntry(
    name: 'Giper',
    status: 'Online',
    avatarAsset: 'assets/images/skin_boy.png',
    isOnline: true,
  ),
  FriendEntry(
    name: 'Carl',
    status: 'Online',
    avatarAsset: 'assets/images/skin_boy.png',
    isOnline: true,
  ),
  FriendEntry(
    name: 'Kid',
    status: '2 hours ago',
    avatarAsset: 'assets/images/skin_girl.png',
    isOnline: false,
  ),
  FriendEntry(
    name: 'Densio',
    status: 'Online',
    avatarAsset: 'assets/images/skin_girl.png',
    isOnline: true,
  ),
];


ChestPrize? pendingChestPrize;
List<ChestPrize> rouletteItems = const [];

int chestOpeningId = 0;

final math.Random _chestRandom = math.Random();

static const int _rouletteWinnerIndex = 30;
  bool isGirlSkin = false;

  String selectedWeaponFilter = 'All';
  String selectedShopRarity = 'Legendary';

  // Skins bought during this app session.
  final Set<String> ownedSkinIds = <String>{};
  final Set<String> equippedWeaponIds = <String>{};
  // Stores one equipped item per weapon.
  // For example, a weapon can have its regular item or its gold skin equipped.
  final Map<String, String> equippedItemByWeaponId = <String, String>{};

  static const List<String> weaponFilters = [
    'All',
    'Melee',
    'Guns',
    'Sniper',
  ];

  static const int hobbyGoal = 12;

  late final List<String> selectedHobbies;
late final List<HobbyTask> tasks;

@override
void initState() {
  super.initState();

  playerName = widget.initialName;
  isGirlSkin = widget.initialIsFemale;

  selectedHobbies = List<String>.unmodifiable(
    widget.initialHobbies,
  );

  tasks = <HobbyTask>[
    if (selectedHobbies.contains('Writing'))
      HobbyTask(
        title: 'Write a short paragraph',
        category: 'Writing',
        xp: 20,
      ),
    if (selectedHobbies.contains('Drawing'))
      HobbyTask(
        title: 'Draw a quick sketch',
        category: 'Drawing',
        xp: 25,
      ),
    if (selectedHobbies.contains('Photography'))
      HobbyTask(
        title: 'Take a creative photograph',
        category: 'Photography',
        xp: 25,
      ),
    if (selectedHobbies.contains('Paper folding / origami'))
      HobbyTask(
        title: 'Fold an origami shape',
        category: 'Paper folding / origami',
        xp: 25,
      ),
  ];
}

  String get skinAsset => isGirlSkin
      ? 'assets/images/skin_girl.png'
      : 'assets/images/skin_boy.png';

  String get movementSheetAsset => isGirlSkin
      ? 'assets/images/girl_idle_sheet.png'
      : 'assets/images/boy_idle_sheet.png';

  String playerName = 'San Diego';

  int get completedCount => tasks.where((task) => task.completed).length;

  bool get allTasksCompleted =>
      tasks.isNotEmpty && tasks.every((task) => task.completed);

  List<WeaponItem> get filteredWeapons {
    if (selectedWeaponFilter == 'All') {
      return shopBaseWeapons;
    }

    return shopBaseWeapons
        .where((weapon) => weapon.filterCategory == selectedWeaponFilter)
        .toList();
  }
void acceptBenRequest() {
  setState(() {
    final alreadyAdded = friendList.any(
      (friend) => friend.name.toLowerCase() == 'ben',
    );

    if (!alreadyAdded) {
      friendList.insert(
        0,
        const FriendEntry(
          name: 'Ben',
          status: 'Online',
          avatarAsset: 'assets/images/skin_boy.png',
          isOnline: true,
        ),
      );
    }

    showBenRequest = false;
  });
}

void declineBenRequest() {
  setState(() {
    showBenRequest = false;
  });
}

void showProfileNotice(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
  void buyWeaponSkin(WeaponSkin skin) {
    if (ownedSkinIds.contains(skin.id)) {
      return;
    }

    if (tokens < skin.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Not enough Tokens! You need ${skin.price - tokens} more.',
          ),
        ),
      );
      return;
    }

    setState(() {
      tokens -= skin.price;
      ownedSkinIds.add(skin.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${skin.name} was added to your Inventory.'),
      ),
    );
  }

  void setWeaponSkin(WeaponItem weapon, String? skinId) {
  if (skinId != null) {
    final isOwnedSkinForThisWeapon = weaponSkins.any(
      (skin) =>
          skin.id == skinId &&
          skin.weaponId == weapon.id &&
          ownedSkinIds.contains(skin.id),
    );

    if (!isOwnedSkinForThisWeapon) return;
  }
  
  setState(() {
    if (skinId == null) {
      // Selecting the default removes the equipped skin.
      equippedItemByWeaponId.remove(weapon.id);
    } else {
      // Each weapon can have only one equipped skin.
      equippedItemByWeaponId[weapon.id] = skinId;
    }
  });
}
void toggleWeaponEquip(WeaponItem weapon) {
  setState(() {
    if (equippedWeaponIds.contains(weapon.id)) {
      equippedWeaponIds.remove(weapon.id);
    } else {
      equippedWeaponIds.add(weapon.id);
    }
  });
}
 Future<void> openTaskCamera(int index) async {
  final task = tasks[index];
  if (task.completed) return;

  final photo = await Navigator.of(context).push<XFile>(
    MaterialPageRoute<XFile>(
      builder: (_) => TaskCameraPage(taskTitle: task.title),
    ),
  );

  if (!mounted || photo == null) return;
  completeTaskWithPhoto(index, photo);
}

void completeTaskWithPhoto(int index, XFile photo) {
  final task = tasks[index];
  if (task.completed) return;

  var earnedChest = false;

  setState(() {
    task.completed = true;
    task.evidencePath = photo.path;

    xp += task.xp;
    tokens += 5;

    if (!task.chestAwarded) {
      task.chestAwarded = true;
      availableChests++;
      earnedChest = true;
    }
  });

  if (earnedChest) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task completed! You earned a chest.'),
      ),
    );
  }
}
  String formatNumber(int value) {
    final digits = value.toString();
    final result = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        result.write(',');
      }
      result.write(digits[i]);
    }

    return result.toString();
  }

  @override
Widget build(BuildContext context) {
  final pages = <Widget>[
    buildHome(),
    buildInventory(),
    buildTasksPage(),
    buildFriendsPage(),
    buildShop(),
  ];

  return Scaffold(
    extendBody: true,
    backgroundColor: bgColor,
    body: showChestScreen
    ? buildChestPage()
    : showProfileScreen
        ? buildProfile()
        : selectedTab == 0
            ? pages[selectedTab]
            : SafeArea(child: pages[selectedTab]),
  bottomNavigationBar:
    showChestScreen || showProfileScreen
        ? null
        : buildBottomNavigation(),
  );
}
List<ChestPrize> get chestPrizePool {
  final goldM4a1 = weaponSkins.firstWhere(
    (skin) => skin.id == 'gold_m4a1',
    
  );

  return <ChestPrize>[
    const ChestPrize(
      id: 'tokens_20',
      title: '20',
      subtitle: 'Tokens',
      kind: ChestPrizeKind.tokens,
      amount: 20,
      assetPath: coinAssetPath,
      weight: 40,
    ),
    const ChestPrize(
      id: 'restore_1',
      title: 'Restore',
      subtitle: '+1 Restore',
      kind: ChestPrizeKind.restore,
      amount: 1,
      assetPath: 'assets/images/restore_logo.png',
      weight: 20,
    ),
    const ChestPrize(
      id: 'tokens_100',
      title: '100',
      subtitle: 'Tokens',
      kind: ChestPrizeKind.tokens,
      amount: 100,
      assetPath: coinAssetPath,
      weight: 25,
    ),
    if (!ownedSkinIds.contains(goldM4a1.id))
      ChestPrize(
        id: 'chest_${goldM4a1.id}',
        title: goldM4a1.name,
        subtitle: '${goldM4a1.weaponName} · ${goldM4a1.rarity}',
        kind: ChestPrizeKind.weaponSkin,
        amount: 0,
        assetPath: goldM4a1.assetPath,
        weaponSkinId: goldM4a1.id,
        weight: 10,
      ),
  ];
}

ChestPrize chooseChestPrize() {
  final prizes = chestPrizePool;
  final totalWeight = prizes.fold<int>(
    0,
    (total, prize) => total + prize.weight,
  );

  var roll = _chestRandom.nextInt(totalWeight);

  for (final prize in prizes) {
    roll -= prize.weight;
    if (roll < 0) return prize;
  }

  return prizes.first;
}

void startChestOpening() {
  if (availableChests <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complete a task to earn a chest.'),
      ),
    );
    return;
  }

  final prizes = chestPrizePool;
  final winningPrize = chooseChestPrize();

  final items = List<ChestPrize>.generate(
    _rouletteWinnerIndex + 6,
    (index) {
      if (index == _rouletteWinnerIndex) {
        return winningPrize;
      }

      return prizes[_chestRandom.nextInt(prizes.length)];
    },
  );

  setState(() {
    availableChests--;
    pendingChestPrize = winningPrize;
    rouletteItems = items;
    isOpeningChest = true;
    chestOpeningId++;
  });
}

void finishChestRoll() {
  if (!mounted) return;

  setState(() {
    isOpeningChest = false;
  });
}

void collectChestPrize() {
  if (isOpeningChest) return;

  final prize = pendingChestPrize;
  if (prize == null) return;

  var rewardMessage = '';

  setState(() {
    switch (prize.kind) {
      case ChestPrizeKind.tokens:
        tokens += prize.amount;
        rewardMessage = 'Collected ${prize.description}.';
        break;

      case ChestPrizeKind.restore:
        restoresLeft += prize.amount;
        rewardMessage = 'Collected ${prize.description}.';
        break;

      case ChestPrizeKind.weaponSkin:
        final skin = weaponSkins.firstWhere(
          (item) => item.id == prize.weaponSkinId,
        );

        if (ownedSkinIds.add(skin.id)) {
          rewardMessage = 'Unlocked ${skin.name} in Inventory!';
        } else {
          tokens += 50;
          rewardMessage = 'Duplicate skin converted into 50 Tokens.';
        }
        break;
    }

    pendingChestPrize = null;
    rouletteItems = const [];
    showChestScreen = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(rewardMessage)),
  );
}
  // HOME SCREEN

  Widget buildHome() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: buildHomeBackground()),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x22000000),
                  Colors.transparent,
                  Color(0x26000000),
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 82),
            child: Column(
              children: [
                buildHomeHeader(),
                const SizedBox(height: 10),
                buildHomeStatusRow(),
                const SizedBox(height: 5),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final characterHeight =
                          math.min(250.0, constraints.maxHeight * 0.68);
                      final characterWidth =
                          math.min(230.0, constraints.maxWidth * 0.88);

                      return Stack(
                        children: [
                          Align(
                            alignment: const Alignment(0, -0.16),
                            child: IdleSpriteSheet(
                              key: ValueKey(movementSheetAsset),
                              assetPath: movementSheetAsset,
                              fallbackAsset: skinAsset,
                              columns: isGirlSkin ? 3 : 2,
                              rows: 2,
                              frameCount: isGirlSkin ? 6 : 4,
                              width: characterWidth.toDouble(),
                              height: characterHeight.toDouble(),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Center(
                              child: buildClaimChestButton(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildHomeBackground() {
    return Image.asset(
      'assets/images/home_background.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Could not load home_background.png: $error');

        return const ColoredBox(
          color: Color(0xFF9C3434),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not load:\n'
                'assets/images/home_background.png\n\n'
                'Check the filename and pubspec.yaml.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  
   Widget buildHomeHeader() {
  final xpProgress = (xp % 100) / 100;

  return Row(
    children: [
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            showProfileScreen = true;
          });
        },
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: homeInk, width: 1.5),
            borderRadius: BorderRadius.circular(3),
          ),
          child: ClipRect(child: buildSmallPortrait()),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              playerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: homeInk,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: xpProgress,
                minHeight: 8,
                backgroundColor: Colors.black,
                color: const Color(0xFF3B69D8),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 9),
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on,
                  color: Color(0xFFFFC928),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  formatNumber(tokens),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          buildRestoreCounter(),
        ],
      ),
    ],
  );
}

  Widget buildRestoreCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/restore_logo.png',
            width: 20,
            height: 20,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.restore_rounded,
                color: Colors.white,
                size: 20,
              );
            },
          ),
          const SizedBox(width: 4),
          Text(
            '$restoresLeft left',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHomeStatusRow() {
    final progress =
        (completedCount / hobbyGoal).clamp(0.0, 1.0).toDouble();

    return SizedBox(
      height: 74,
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Hobby Progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 14,
                            backgroundColor: Colors.black,
                            color: const Color(0xFF3B69D8),
                          ),
                          Text(
                            '$completedCount/$hobbyGoal',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 110,
            height: 74,
            decoration: BoxDecoration(
              color: const Color(0xFFDF171B),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFFE278),
                  size: 39,
                ),
                Text(
                  '$streak Days',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSmallPortrait() {
    return Image.asset(
      skinAsset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.none,
      errorBuilder: (context, error, stackTrace) {
        return FittedBox(
          fit: BoxFit.contain,
          child: Text(
            isGirlSkin ? '👩‍🎨' : '🧑‍🎨',
            style: const TextStyle(fontSize: 100),
          ),
        );
      },
    );
  }

  Widget buildCharacterImage() {
    return Image.asset(
      skinAsset,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
      errorBuilder: (context, error, stackTrace) {
        return FittedBox(
          fit: BoxFit.contain,
          child: Text(
            isGirlSkin ? '👩‍🎨' : '🧑‍🎨',
            style: const TextStyle(fontSize: 190),
          ),
        );
      },
    );
  }
  Widget buildChestPage() {
  final prize = pendingChestPrize;

  return Container(
    color: const Color(0xFF1B1917),
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: isOpeningChest
                      ? null
                      : () {
                          setState(() {
                            showChestScreen = false;
                          });
                        },
                  icon: const Icon(Icons.arrow_back),
                ),
                const Text(
                  'Chest',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$availableChests available',
                  style: const TextStyle(color: Colors.white60),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: prize == null
                  ? buildChestReadyContent()
                  : buildChestOpeningContent(prize),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildChestReadyContent() {
  final prizes = chestPrizePool;

  return Column(
    children: [
      Text(
        availableChests > 0
            ? 'You have $availableChests chest(s) to open.'
            : 'Complete a task to earn a chest.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70),
      ),
      const SizedBox(height: 8),
      const Text(
        'Opening a chest does not cost Tokens.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white54, fontSize: 12),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: 210,
        height: 200,
        child: buildAssetImage(chestAssetPath),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: availableChests > 0 ? startChestOpening : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF2B924),
            foregroundColor: Colors.black,
          ),
          child: Text(
            availableChests > 0
                ? 'Open chest'
                : 'No chest available',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
      const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Possible wins',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: prizes.length,
          separatorBuilder: (context, index) =>
              const SizedBox(width: 8),
          itemBuilder: (context, index) {
            return buildChestPrizeTile(
              prizes[index],
              width: 88,
              height: 108,
            );
          },
        ),
      ),
    ],
  );
}

Widget buildChestOpeningContent(ChestPrize prize) {
  return Column(
    children: [
      Text(
        isOpeningChest ? 'Opening your chest' : 'Chest opened!',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        isOpeningChest ? 'Good luck!' : 'You won ${prize.description}!',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white60),
      ),
      const SizedBox(height: 12),

      if (isOpeningChest)
        SizedBox(
          height: 145,
          child: LootRoulette(
            key: ValueKey<int>(chestOpeningId),
            items: rouletteItems,
            winnerIndex: _rouletteWinnerIndex,
            onFinished: finishChestRoll,
          ),
        )
      else
        Center(
          child: buildChestPrizeTile(
            prize,
            width: 190,
            height: 125,
            highlighted: true,
          ),
        ),

      const SizedBox(height: 18),
      SizedBox(
        width: 190,
        height: 180,
        child: buildAssetImage(chestAssetPath),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isOpeningChest ? null : collectChestPrize,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF2B924),
            foregroundColor: Colors.black,
          ),
          child: Text(
            isOpeningChest ? 'Opening...' : 'Collect',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildChestPrizeTile(
  ChestPrize prize, {
  required double width,
  required double height,
  bool highlighted = false,
}) {
  return Container(
    width: width,
    height: height,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFF24232A),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: highlighted
            ? const Color(0xFFF2B924)
            : Colors.white12,
        width: highlighted ? 2 : 1,
      ),
    ),
    child: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: buildAssetImage(prize.assetPath),
          ),
        ),
        Text(
          prize.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          prize.subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFFF2B924),
            fontSize: 10,
          ),
        ),
      ],
    ),
  );
}
Widget buildClaimChestButton() {
  return Material(
    color: const Color(0xFFF1EFEC),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() {
          showChestScreen = true;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              availableChests > 0
                  ? 'Open Chest ($availableChests)'
                  : 'Chest',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              chestAssetPath,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.inventory_2_rounded,
                  color: Color(0xFFDDAA12),
                  size: 36,
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

  // BOTTOM NAVIGATION

  Widget buildBottomNavigation() {
    const icons = <IconData>[
  Icons.home_outlined,
  Icons.inventory_2_outlined,
  Icons.camera_alt_outlined,
  Icons.person_outline,
  Icons.shopping_cart_outlined,
];

const labels = <String>[
  'Home',
  'Inventory',
  'Tasks',
  'Friends',
  'Shop',
];

    return Container(
      color: selectedTab == 0 ? Colors.transparent : cardColor,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: List.generate(icons.length, (index) {
              final iconColor = selectedTab == 0
                  ? homeInk
                  : (selectedTab == index ? purple : Colors.white70);

              return Expanded(
                child: Tooltip(
                  message: labels[index],
                  child: IconButton(
                    onPressed: () {
                      setState(() => selectedTab = index);
                    },
                    icon: Icon(
                      icons[index],
                      size: 31,
                      color: iconColor,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // INVENTORY PAGE

    // INVENTORY PAGE

   Widget buildInventory() {
    final visibleWeapons = filteredWeapons;
    final equippedCount = equippedWeaponIds.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inventory',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '8 weapons · $equippedCount equipped',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: weaponFilters.map((filter) {
                final isSelected = selectedWeaponFilter == filter;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: const Color(0xFFF2B924),
                    backgroundColor: const Color(0xFF1E2433),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedWeaponFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: visibleWeapons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, index) {
                return buildInventoryWeaponCard(visibleWeapons[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  WeaponSkin? findEquippedSkin(WeaponItem weapon) {
    final equippedId = equippedItemByWeaponId[weapon.id];

    if (equippedId == null) return null;

    for (final skin in weaponSkins) {
      if (skin.id == equippedId && skin.weaponId == weapon.id) {
        return skin;
      }
    }

    return null;
  }

 Widget buildInventoryWeaponCard(WeaponItem weapon) {
  final equippedSkin = findEquippedSkin(weapon);

  final ownedSkinsForWeapon = weaponSkins.where((skin) {
    return skin.weaponId == weapon.id && ownedSkinIds.contains(skin.id);
  }).toList();

  final isWeaponEquipped = equippedWeaponIds.contains(weapon.id);
  final displayedImagePath = equippedSkin?.assetPath ?? weapon.assetPath;
  final displayedSkinName = equippedSkin?.name ?? 'Default skin';

  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF1B202E),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isWeaponEquipped
            ? green
            : equippedSkin != null
                ? const Color(0xFFF2B924)
                : const Color(0xFF2E364D),
        width: isWeaponEquipped || equippedSkin != null ? 1.8 : 1.2,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Center(child: buildAssetImage(displayedImagePath)),
              if (isWeaponEquipped)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.check_circle,
                    color: green,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
        Text(
          weapon.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          displayedSkinName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: equippedSkin == null
                ? Colors.white54
                : const Color(0xFFF2B924),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),

        // Larger Equip button on the left; smaller Skins button on the right.
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SizedBox(
                width: double.infinity,
                height: 38,
                child: ElevatedButton(
                  onPressed: () => toggleWeaponEquip(weapon),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isWeaponEquipped
                        ? green
                        : const Color(0xFFF2B924),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    isWeaponEquipped ? 'Unequip' : 'Equip',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: Tooltip(
                message: ownedSkinsForWeapon.isEmpty
                    ? 'No purchased skins yet'
                    : '${ownedSkinsForWeapon.length} purchased skins',
                child: SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: OutlinedButton(
                    onPressed: () => openWeaponSkins(weapon),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF2B924),
                      side: const BorderSide(
                        color: Color(0xFFF2B924),
                      ),
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.palette_outlined,
                          size: 12,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            'Skins',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  Future<void> openWeaponSkins(WeaponItem weapon) async {
    final ownedSkinsForWeapon = weaponSkins.where((skin) {
      return skin.weaponId == weapon.id && ownedSkinIds.contains(skin.id);
    }).toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1B202E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        final currentSkinId = equippedItemByWeaponId[weapon.id];
        final sheetHeight = MediaQuery.of(sheetContext).size.height * 0.68;

        return SafeArea(
          top: false,
          child: SizedBox(
            height: sheetHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${weapon.name} skins',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Text(
                    'Choose the default weapon or one of your purchased skins.',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        // The original weapon is always available.
                        buildWeaponSkinOption(
                          assetPath: weapon.assetPath,
                          title: 'Default ${weapon.name}',
                          subtitle: 'Original weapon',
                          isEquipped: currentSkinId == null,
                          actionLabel:
                              currentSkinId == null ? 'Equipped' : 'Use',
                          actionEnabled: currentSkinId != null,
                          onPressed: () {
                            setWeaponSkin(weapon, null);
                            Navigator.of(sheetContext).pop();
                          },
                        ),

                        if (ownedSkinsForWeapon.isEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF242938),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'You do not own any ${weapon.name} skins yet. '
                              'Buy one in the Shop to equip it here.',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ),

                        // Only purchased skins for this specific weapon
                        // appear in this list.
                        for (final skin in ownedSkinsForWeapon)
                          buildWeaponSkinOption(
                            assetPath: skin.assetPath,
                            title: skin.name,
                            subtitle: '${skin.weaponName} · ${skin.rarity}',
                            isEquipped: currentSkinId == skin.id,
                            actionLabel: currentSkinId == skin.id
                                ? 'Unequip'
                                : 'Equip',
                            actionEnabled: true,
                            onPressed: () {
                              if (currentSkinId == skin.id) {
                                setWeaponSkin(weapon, null);
                              } else {
                                setWeaponSkin(weapon, skin.id);
                              }

                              Navigator.of(sheetContext).pop();
                            },
                          ),
                      ],
                    ),
                  ),
                  if (ownedSkinsForWeapon.isEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            selectedShopRarity = 'Legendary';
                            selectedTab = 4;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: const Text('Open Shop'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildWeaponSkinOption({
    required String assetPath,
    required String title,
    required String subtitle,
    required bool isEquipped,
    required String actionLabel,
    required bool actionEnabled,
    required VoidCallback onPressed,
  }) {
    final actionColor = actionLabel == 'Unequip'
        ? Colors.redAccent
        : isEquipped
            ? Colors.greenAccent
            : const Color(0xFFF2B924);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF242938),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEquipped ? actionColor : Colors.white12,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFF171B25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: buildAssetImage(assetPath),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: actionEnabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: actionColor,
              side: BorderSide(color: actionColor),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAssetImage(String path) {
    return Image.asset(
      path,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.broken_image_outlined,
          color: Colors.white38,
          size: 38,
        );
      },
    );
  }
  // TASKS PAGE

  Widget buildTasksPage() {
    final progress = tasks.isEmpty ? 0.0 : completedCount / tasks.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        const Text(
          "Today's Tasks",
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Open the camera, capture your task, and submit the photo.',
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: cardColor,
            color: green,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$completedCount/${tasks.length} completed',
          style: const TextStyle(color: purple),
        ),
        const SizedBox(height: 14),
        ...List.generate(tasks.length, (index) => taskCard(index)),
        if (allTasksCompleted)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              '🎉 All tasks completed! Great work today.',
              style: TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget taskCard(int index) {
    final task = tasks[index];
  final actionColor = task.completed ? green : purple;

  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: actionColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            task.completed
                ? Icons.check_circle_rounded
                : Icons.camera_alt_outlined,
            color: actionColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration:
                      task.completed ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${task.category} • +${task.xp} XP',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              if (task.completed) ...[
                const SizedBox(height: 3),
                const Text(
                  'Photo submitted',
                  style: TextStyle(
                    color: green,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 96,
          height: 40,
          child: ElevatedButton.icon(
            onPressed: task.completed ? null : () => openTaskCamera(index),
            icon: Icon(
              task.completed
                  ? Icons.check_rounded
                  : Icons.camera_alt_outlined,
              size: 16,
            ),
            label: Text(task.completed ? 'Done' : 'Camera'),
            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: Colors.black,
              disabledBackgroundColor: green.withValues(alpha: 0.65),
              disabledForegroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  // SHOP PAGE

  Widget buildShop() {
    final featuredSkin = weaponSkins.firstWhere((skin) => skin.featured);
    final gridSkins = weaponSkins
        .where(
          (skin) =>
              !skin.featured && skin.rarity == selectedShopRarity,
        )
        .toList();

    return Container(
      color: const Color(0xFF10141D),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shop',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Weapon skins',
                      style: TextStyle(color: Colors.white60, fontSize: 15),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2433),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF2E364D)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: Color(0xFFF2B924),
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatNumber(tokens),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Featured Gold AK-47
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B202E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFD4A237),
                  width: 1.3,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF332915),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Featured · ${featuredSkin.rarity}',
                            style: const TextStyle(
                              color: Color(0xFFF2B924),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          featuredSkin.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${featuredSkin.weaponName} skin',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        buildShopBuyButton(
                          featuredSkin,
                          featured: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 112,
                    height: 105,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF3A3528)),
                    ),
                    child: buildAssetImage(featuredSkin.assetPath),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rarity filters
            Wrap(
              spacing: 10,
              children: ['Legendary', 'Rare', 'Epic'].map((rarity) {
                final isSelected = selectedShopRarity == rarity;

                return ChoiceChip(
                  label: Text(rarity),
                  selected: isSelected,
                  selectedColor: const Color(0xFFF2B924),
                  backgroundColor: const Color(0xFF1E2433),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) {
                    setState(() {
                      selectedShopRarity = rarity;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            if (gridSkins.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'No $selectedShopRarity skins available yet.',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: gridSkins.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (context, index) {
                  return buildShopSkinCard(gridSkins[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget buildShopSkinCard(WeaponSkin skin) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B202E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ownedSkinIds.contains(skin.id)
              ? Colors.greenAccent
              : const Color(0xFF474270),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: buildAssetImage(skin.assetPath),
            ),
          ),
          Text(
            skin.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Text(
            '${skin.weaponName} · ${skin.rarity}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFF2B924),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 5),
          buildShopBuyButton(skin),
        ],
      ),
    );
  }

  Widget buildShopBuyButton(
    WeaponSkin skin, {
    bool featured = false,
  }) {
    if (ownedSkinIds.contains(skin.id)) {
      return const Text(
        'OWNED',
        style: TextStyle(
          color: Colors.greenAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return SizedBox(
      height: featured ? 36 : 30,
      child: ElevatedButton(
        onPressed: () => buyWeaponSkin(skin),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF2B924),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (featured) ...[
              const Text(
                'Buy ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
            const Icon(
              Icons.monetization_on_rounded,
              size: 15,
            ),
            const SizedBox(width: 3),
            Text(
              '${skin.price}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // REWARDS PAGE

  // PROFILE PAGE

  Widget buildProfile() {
  return Container(
    color: const Color(0xFFF7F3EC),
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () {
                setState(() {
                  showProfileScreen = false;
                  selectedTab = 0;
                });
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Color(0xFF29251F),
              ),
            ),
          ),

          Row(
            children: [
              Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF20A7E8),
                    width: 3,
                  ),
                ),
                child: ClipRect(
                  child: Image.asset(
                    skinAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person,
                        color: Color(0xFF29251F),
                        size: 40,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playerName,
                      style: const TextStyle(
                        color: Color(0xFF29251F),
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                        selectedHobbies.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                         style: const TextStyle(
                      color: Color(0xFF77716A),
                      fontSize: 12,
                     ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              buildProfileStatCard(
                icon: Icons.local_fire_department,
                value: '$streak',
                label: 'day streak',
              ),
              const SizedBox(width: 8),
              buildProfileStatCard(
                icon: Icons.monetization_on,
                value: formatNumber(tokens),
                label: 'coins',
              ),
              const SizedBox(width: 8),
              buildProfileStatCard(
                icon: Icons.check,
                value: '$completedCount',
                label: 'tasks done',
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            'Milestones',
            style: TextStyle(
              color: Color(0xFF29251F),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              buildMilestoneCard(7),
              buildMilestoneCard(14),
              buildMilestoneCard(30),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            'Account',
            style: TextStyle(
              color: Color(0xFF29251F),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE6DED2)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                buildProfileAccountRow(
                  'Edit profile',
                  onTap: openEditProfileDialog,
                ),
                const Divider(
                  height: 1,
                  indent: 12,
                  endIndent: 12,
                  color: Color(0xFFEFE9E0),
                ),
                buildProfileAccountRow(
                  'Notifications',
                  onTap: () {
                    showProfileNotice(
                      'Notification settings are not connected yet.',
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  indent: 12,
                  endIndent: 12,
                  color: Color(0xFFEFE9E0),
                ),
                buildProfileAccountRow(
                  'Privacy',
                  onTap: () {
                    showProfileNotice(
                      'Privacy settings are not connected yet.',
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  indent: 12,
                  endIndent: 12,
                  color: Color(0xFFEFE9E0),
                ),
                buildProfileAccountRow(
                  'Sign out',
                  isDanger: true,
                  showChevron: false,
                  onTap: () {
                    showProfileNotice(
                      'Sign out will be available when accounts are added.',
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildProfileStatCard({
  required IconData icon,
  required String value,
  required String label,
}) {
  return Expanded(
    child: Container(
      height: 76,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
        horizontal: 3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE6DED2)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFC94719), size: 18),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF29251F),
              fontSize: 16,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF77716A),
              fontSize: 9,
              height: 1,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildMilestoneCard(int days) {
  final earned = streak >= days;
  final daysRemaining = math.max(0, days - streak);

  return Expanded(
    child: Column(
      children: [
        CircleAvatar(
          radius: 21,
          backgroundColor: earned
              ? const Color(0xFFC94719)
              : const Color(0xFFECE5D9),
          child: Icon(
            earned ? Icons.check : Icons.lock,
            color: earned ? Colors.white : const Color(0xFF70695F),
            size: 19,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '$days days',
          style: const TextStyle(
            color: Color(0xFF29251F),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          earned ? 'Earned' : '$daysRemaining days to go',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF77716A),
            fontSize: 9,
          ),
        ),
      ],
    ),
  );
}

Widget buildProfileAccountRow(
  String label, {
  required VoidCallback onTap,
  bool isDanger = false,
  bool showChevron = true,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isDanger
                    ? const Color(0xFFC33119)
                    : const Color(0xFF29251F),
                fontSize: 12,
                fontWeight: isDanger ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (showChevron)
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF77716A),
              size: 20,
            ),
        ],
      ),
    ),
  );
}
Widget buildFriendsPage() {
  final query = friendSearchQuery.trim().toLowerCase();

  final visibleFriends = friendList.where((friend) {
    return query.isEmpty || friend.name.toLowerCase().contains(query);
  }).toList();

  final onlineCount = friendList.where((friend) => friend.isOnline).length;

  return Container(
    color: const Color(0xFF1E2027),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 90),
      children: [
        const Text(
          'Friends',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
            decorationColor: Color(0xFF25A9F0),
            decorationThickness: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$onlineCount online - ${friendList.length} friends',
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 14),

        TextField(
          onChanged: (value) {
            setState(() {
              friendSearchQuery = value;
            });
          },
          style: const TextStyle(color: Color(0xFF29251F)),
          decoration: InputDecoration(
            hintText: 'Search friends',
            hintStyle: const TextStyle(color: Color(0xFF746B68)),
            filled: true,
            fillColor: const Color(0xFFF3E0E0),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        if (showBenRequest) ...[
          const SizedBox(height: 16),
          const Text(
            'Friend request',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 7),
          buildBenFriendRequestCard(),
        ],

        const SizedBox(height: 18),
        const Padding(
          padding: EdgeInsets.only(left: 6),
          child: Text(
            'Your friends',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
        const SizedBox(height: 8),

        if (visibleFriends.isEmpty)
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'No friends found.',
              style: TextStyle(color: Colors.white60),
            ),
          )
        else
          ...visibleFriends.map(buildFriendRow),
      ],
    ),
  );
}

Widget buildBenFriendRequestCard() {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFD9D9DC),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ben',
          style: TextStyle(
            color: Color(0xFF29251F),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            buildFriendAvatar('assets/images/skin_boy.png'),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ben',
                    style: TextStyle(
                      color: Color(0xFF29251F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '2 mutual friends',
                    style: TextStyle(
                      color: Color(0xFF514B44),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: acceptBenRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34D52E),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('Accept'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: declineBenRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF414141),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('Decline'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildFriendRow(FriendEntry friend) {
  final actionLabel = friend.isOnline ? 'Invite' : 'Message';

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        buildFriendAvatar(friend.avatarAsset),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                friend.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              Text(
                friend.status,
                style: TextStyle(
                  color: friend.isOnline
                      ? const Color(0xFF31D55B)
                      : Colors.white60,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 78,
          height: 35,
          child: ElevatedButton(
            onPressed: () {
              final message = friend.isOnline
                  ? 'Invite sent to ${friend.name}.'
                  : 'Chat with ${friend.name} is not connected yet.';

              showProfileNotice(message);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF181818),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildFriendAvatar(String assetPath) {
  return Container(
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(1.5),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(
        color: const Color(0xFF20A7E8),
        width: 1.5,
      ),
    ),
    child: ClipRect(
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.none,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.person,
            color: Colors.black54,
          );
        },
      ),
    ),
  );
}
void openEditProfileDialog() {
  final formKey = GlobalKey<FormState>();
  var editedName = playerName;
  var editedIsFemale = isGirlSkin;

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFFF7F3EC),
            title: const Text(
              'Edit profile',
              style: TextStyle(color: Color(0xFF29251F)),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      initialValue: editedName,
                      maxLength: 30,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        color: Color(0xFF29251F),
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Player name',
                        labelStyle: TextStyle(
                          color: Color(0xFF514B44),
                        ),
                        counterText: '',
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFD6CABB),
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        editedName = value;
                      },
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Gender',
                      style: TextStyle(
                        color: Color(0xFF514B44),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Male'),
                          selected: !editedIsFemale,
                          selectedColor: const Color(0xFFFFDBCF),
                          backgroundColor: Colors.white,
                          labelStyle: const TextStyle(
                            color: Color(0xFF29251F),
                          ),
                          onSelected: (_) {
                            setDialogState(() {
                              editedIsFemale = false;
                            });
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Female'),
                          selected: editedIsFemale,
                          selectedColor: const Color(0xFFFFDBCF),
                          backgroundColor: Colors.white,
                          labelStyle: const TextStyle(
                            color: Color(0xFF29251F),
                          ),
                          onSelected: (_) {
                            setDialogState(() {
                              editedIsFemale = true;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) {
                    return;
                  }

                  setState(() {
                    playerName = editedName.trim();
                    isGirlSkin = editedIsFemale;
                  });

                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}
  Widget statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class FriendEntry {
  const FriendEntry({
    required this.name,
    required this.status,
    required this.avatarAsset,
    required this.isOnline,
  });

  final String name;
  final String status;
  final String avatarAsset;
  final bool isOnline;
}
// Idle animation: sprite frames are read left-to-right, then top-to-bottom.
class LootRoulette extends StatefulWidget {
  const LootRoulette({
    super.key,
    required this.items,
    required this.winnerIndex,
    required this.onFinished,
  });

  final List<ChestPrize> items;
  final int winnerIndex;
  final VoidCallback onFinished;

  @override
  State<LootRoulette> createState() => _LootRouletteState();
}

class _LootRouletteState extends State<LootRoulette> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();

    _controller = PageController(viewportFraction: 0.34);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      if (!_controller.hasClients) {
        widget.onFinished();
        return;
      }

      await _controller.animateToPage(
        widget.winnerIndex,
        duration: const Duration(milliseconds: 5200),
        curve: Curves.easeOutCubic,
      );

      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 145,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final prize = widget.items[index];
                final isWinner = index == widget.winnerIndex;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 14,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF24232A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isWinner
                            ? const Color(0xFFF2B924)
                            : Colors.white12,
                        width: isWinner ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(
                              prize.assetPath,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.card_giftcard,
                                  color: Colors.amber,
                                );
                              },
                            ),
                          ),
                        ),
                        Text(
                          prize.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          prize.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFF2B924),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Yellow center marker for the winning prize.
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Container(
                  width: 3,
                  color: const Color(0xFFF2B924),
                ),
              ),
            ),
          ),
          const Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Icon(
                Icons.arrow_drop_down_rounded,
                color: Color(0xFFF2B924),
                size: 34,
              ),
            ),
          ),
          const Positioned(
            bottom: -10,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Icon(
                Icons.arrow_drop_up_rounded,
                color: Color(0xFFF2B924),
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
class IdleSpriteSheet extends StatefulWidget {
  const IdleSpriteSheet({
    super.key,
    required this.assetPath,
    required this.fallbackAsset,
    required this.columns,
    required this.rows,
    required this.frameCount,
    required this.width,
    required this.height,
  });

  final String assetPath;
  final String fallbackAsset;
  final int columns;
  final int rows;
  final int frameCount;
  final double width;
  final double height;

  @override
  State<IdleSpriteSheet> createState() => _IdleSpriteSheetState();
}

class _IdleSpriteSheetState extends State<IdleSpriteSheet>
    with SingleTickerProviderStateMixin {
  ui.Image? _sheetImage;
  List<Rect> _frameSources = const <Rect>[];
  List<Offset> _frameFootAnchors = const <Offset>[];
  double _commonScale = 1;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    final safeFrameCount = widget.frameCount > 0 ? widget.frameCount : 1;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: safeFrameCount * 350),
    )..repeat();

    _loadSpriteSheet();
  }

  Future<void> _loadSpriteSheet() async {
    ui.Image? decodedImage;

    try {
      if (widget.columns <= 0 ||
          widget.rows <= 0 ||
          widget.frameCount <= 0) {
        debugPrint('Sprite sheet needs positive rows, columns, and frames.');
        return;
      }

      final data = await rootBundle.load(widget.assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      final codec = await ui.instantiateImageCodec(bytes);
      final frameInfo = await codec.getNextFrame();
      codec.dispose();

      final image = frameInfo.image;
      decodedImage = image;

      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );

      if (byteData == null) {
        image.dispose();
        decodedImage = null;
        return;
      }

      final pixels = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      final availableFrames =
          math.min(widget.frameCount, widget.columns * widget.rows).toInt();

      final sources = <Rect>[];
      final anchors = <Offset>[];

      double maxLeftExtent = 0;
      double maxRightExtent = 0;
      double maxHeightAboveFoot = 0;

      for (var frame = 0; frame < availableFrames; frame++) {
        final column = frame % widget.columns;
        final row = frame ~/ widget.columns;

        final cellLeft = (column * image.width) ~/ widget.columns;
        final cellRight = ((column + 1) * image.width) ~/ widget.columns;
        final cellTop = (row * image.height) ~/ widget.rows;
        final cellBottom = ((row + 1) * image.height) ~/ widget.rows;

        var minX = cellRight;
        var minY = cellBottom;
        var maxX = cellLeft - 1;
        var maxY = cellTop - 1;
        var foundVisiblePixel = false;

        // Pass one: find the visible bounds of this frame.
        for (var y = cellTop; y < cellBottom; y++) {
          for (var x = cellLeft; x < cellRight; x++) {
            final alphaIndex = ((y * image.width) + x) * 4 + 3;

            if (pixels[alphaIndex] > 8) {
              foundVisiblePixel = true;

              if (x < minX) minX = x;
              if (y < minY) minY = y;
              if (x > maxX) maxX = x;
              if (y > maxY) maxY = y;
            }
          }
        }

        final Rect sourceRect;
        final Offset footAnchor;

        if (foundVisiblePixel) {
          // Pass two: find the center of the lowest visible row.
          var footXSum = 0.0;
          var footPixelCount = 0;

          for (var x = minX; x <= maxX; x++) {
            final alphaIndex = ((maxY * image.width) + x) * 4 + 3;

            if (pixels[alphaIndex] > 8) {
              footXSum += x + 0.5;
              footPixelCount++;
            }
          }

          final footX = footPixelCount > 0
              ? footXSum / footPixelCount
              : (minX + maxX + 1) / 2;

          sourceRect = Rect.fromLTRB(
            minX.toDouble(),
            minY.toDouble(),
            (maxX + 1).toDouble(),
            (maxY + 1).toDouble(),
          );

          // The bottom of the lowest visible pixel row is the foot anchor.
          footAnchor = Offset(footX, (maxY + 1).toDouble());
        } else {
          // Fallback for a fully transparent frame cell.
          sourceRect = Rect.fromLTRB(
            cellLeft.toDouble(),
            cellTop.toDouble(),
            cellRight.toDouble(),
            cellBottom.toDouble(),
          );
          footAnchor = Offset(sourceRect.center.dx, sourceRect.bottom);
        }

        sources.add(sourceRect);
        anchors.add(footAnchor);

        maxLeftExtent = math
            .max(maxLeftExtent, footAnchor.dx - sourceRect.left)
            .toDouble();
        maxRightExtent = math
            .max(maxRightExtent, sourceRect.right - footAnchor.dx)
            .toDouble();
        maxHeightAboveFoot = math
            .max(maxHeightAboveFoot, footAnchor.dy - sourceRect.top)
            .toDouble();
      }

      if (sources.isEmpty) {
        image.dispose();
        decodedImage = null;
        return;
      }

      // Keep the character inside the widget while anchoring its feet.
      final maxHorizontalReach =
          math.max(maxLeftExtent, maxRightExtent).toDouble();

      final horizontalScale = maxHorizontalReach > 0
          ? widget.width / (2 * maxHorizontalReach)
          : double.infinity;

      final verticalScale = maxHeightAboveFoot > 0
          ? widget.height / maxHeightAboveFoot
          : double.infinity;

      final scale = math.min(horizontalScale, verticalScale).toDouble();

      if (!mounted) {
        image.dispose();
        decodedImage = null;
        return;
      }

      setState(() {
        _sheetImage = image;
        _frameSources = sources;
        _frameFootAnchors = anchors;
        _commonScale = scale;
      });

      // The State now owns the decoded image.
      decodedImage = null;
    } catch (error) {
      decodedImage?.dispose();
      debugPrint('Could not load sprite sheet ${widget.assetPath}: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _sheetImage;

    if (image == null ||
        _frameSources.isEmpty ||
        _frameFootAnchors.isEmpty) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Image.asset(
          widget.fallbackAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.person_rounded,
                color: Colors.white38,
                size: 96,
              ),
            );
          },
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final frameIndex = (_controller.value * _frameSources.length)
              .floor()
              .clamp(0, _frameSources.length - 1)
              .toInt();

          return CustomPaint(
            size: Size(widget.width, widget.height),
            painter: _FootAnchoredSpritePainter(
              image: image,
              frameSources: _frameSources,
              frameFootAnchors: _frameFootAnchors,
              frameIndex: frameIndex,
              scale: _commonScale,
              commonFootAnchor: Offset(
                widget.width / 2,
                widget.height,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _sheetImage?.dispose();
    super.dispose();
  }
}

class _FootAnchoredSpritePainter extends CustomPainter {
  const _FootAnchoredSpritePainter({
    required this.image,
    required this.frameSources,
    required this.frameFootAnchors,
    required this.frameIndex,
    required this.scale,
    required this.commonFootAnchor,
  });

  final ui.Image image;
  final List<Rect> frameSources;
  final List<Offset> frameFootAnchors;
  final int frameIndex;
  final double scale;
  final Offset commonFootAnchor;

  @override
  void paint(Canvas canvas, Size size) {
    if (frameSources.isEmpty || frameFootAnchors.isEmpty) return;

    final safeIndex =
        frameIndex.clamp(0, frameSources.length - 1).toInt();

    final sourceRect = frameSources[safeIndex];
    final frameFoot = frameFootAnchors[safeIndex];

    final destinationRect = Rect.fromLTWH(
      commonFootAnchor.dx -
          ((frameFoot.dx - sourceRect.left) * scale),
      commonFootAnchor.dy -
          ((frameFoot.dy - sourceRect.top) * scale),
      sourceRect.width * scale,
      sourceRect.height * scale,
    );

    canvas.drawImageRect(
      image,
      sourceRect,
      destinationRect,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(
    covariant _FootAnchoredSpritePainter oldDelegate,
  ) {
    return oldDelegate.image != image ||
        oldDelegate.frameSources != frameSources ||
        oldDelegate.frameFootAnchors != frameFootAnchors ||
        oldDelegate.frameIndex != frameIndex ||
        oldDelegate.scale != scale ||
        oldDelegate.commonFootAnchor != commonFootAnchor;
  }
}
const Color _setupBackground = Color(0xFFFAF6F0);
const Color _setupInk = Color(0xFF211E1B);
const Color _setupAccent = Color(0xFFCC401B);
const Color _setupBorder = Color(0xFFE4DACD);
const Color _setupMuted = Color(0xFF6C655F);

const TextStyle _setupHeading = TextStyle(
  color: _setupInk,
  fontFamily: 'serif',
  fontSize: 27,
  fontWeight: FontWeight.bold,
);

const TextStyle _setupBody = TextStyle(
  color: _setupMuted,
  fontSize: 13,
);

const TextStyle _setupFieldLabel = TextStyle(
  color: _setupInk,
  fontSize: 12,
  fontWeight: FontWeight.bold,
);

class _SetupHobby {
  const _SetupHobby({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String name;
  final String description;
  final IconData icon;
  final Color color;
}

const List<_SetupHobby> _setupHobbies = <_SetupHobby>[
  _SetupHobby(
    name: 'Writing',
    description: 'Writing prompts and practice',
    icon: Icons.edit_outlined,
    color: Color(0xFFC94719),
  ),
  _SetupHobby(
    name: 'Drawing',
    description: 'Sketches and art challenges',
    icon: Icons.brush_outlined,
    color: Color(0xFF315DB5),
  ),
  _SetupHobby(
    name: 'Photography',
    description: 'Photo and camera challenges',
    icon: Icons.camera_alt_outlined,
    color: Color(0xFF946A00),
  ),
  _SetupHobby(
    name: 'Paper folding / origami',
    description: 'Paper folding projects',
    icon: Icons.layers_outlined,
    color: Color(0xFF237444),
  ),
];

class HobbyOnboarding extends StatefulWidget {
  const HobbyOnboarding({super.key});

  @override
  State<HobbyOnboarding> createState() => _HobbyOnboardingState();
}

class _HobbyOnboardingState extends State<HobbyOnboarding> {
  // 0 = loading, 1 = gender, 2 = hobbies, 3 = account preview.
  int _page = 0;

  String? _selectedGender;
  final Set<String> _selectedHobbies = <String>{};
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // This is a short visual loading screen, not a backend connection.
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      setState(() {
        _page = 1;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _finishSetup() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name.'),
        ),
      );
      return;
    }

    if (_selectedGender == null || _selectedHobbies.isEmpty) {
      return;
    }

    // Keep the selected hobbies in the same order as the selection screen.
    final hobbies = _setupHobbies
        .where((hobby) => _selectedHobbies.contains(hobby.name))
        .map((hobby) => hobby.name)
        .toList(growable: false);

    final isFemale = _selectedGender == 'Female';

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HobbyHomePage(
          initialName: name,
          initialIsFemale: isFemale,
          initialHobbies: hobbies,
        ),
      ),
    );
  }

  Widget _pageLayout({
    required List<Widget> children,
    required Widget footer,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: footer,
        ),
      ],
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _setupAccent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE3DAD0),
          disabledForegroundColor: const Color(0xFF827971),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _backAndContinue({
    required VoidCallback onBack,
    required VoidCallback? onContinue,
    required String label,
  }) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _setupInk,
                side: const BorderSide(color: _setupBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'Back',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: _primaryButton(label, onContinue),
        ),
      ],
    );
  }

  Widget _stepHeader(int step) {
    Widget line(Color color) {
      return Expanded(
        child: Container(
          height: 5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step $step of 2',
          style: _setupBody,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            line(_setupAccent),
            const SizedBox(width: 6),
            line(step == 2 ? _setupAccent : _setupBorder),
          ],
        ),
      ],
    );
  }

  Widget _loadingPage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 145,
                    height: 145,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _setupBorder),
                    ),
                  ),
                  const Icon(
                    Icons.local_fire_department,
                    size: 70,
                    color: _setupAccent,
                  ),
                  const Positioned(
                    top: 12,
                    left: 15,
                    child: Icon(
                      Icons.edit_outlined,
                      color: Color(0xFFC94719),
                    ),
                  ),
                  const Positioned(
                    top: 12,
                    right: 15,
                    child: Icon(
                      Icons.brush_outlined,
                      color: Color(0xFF315DB5),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    left: 15,
                    child: Icon(
                      Icons.layers_outlined,
                      color: Color(0xFF237444),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    right: 15,
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: Color(0xFF946A00),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
            const Text(
              'HobbyStreak',
              style: TextStyle(
                color: _setupInk,
                fontFamily: 'serif',
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Build a streak with the hobbies\nyou love.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _setupMuted,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 70),
            const Text(
              'Loading',
              style: TextStyle(
                color: _setupMuted,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 260,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  minHeight: 12,
                  backgroundColor: Color(0xFFECE4D8),
                  color: _setupAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderOption(String gender) {
    final selected = _selectedGender == gender;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _selectedGender = gender;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _setupInk,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 15,
          ),
          side: BorderSide(
            color: selected ? _setupAccent : _setupBorder,
            width: selected ? 1.5 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                gender,
                style: const TextStyle(
                  color: _setupInk,
                  fontSize: 16,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                color: _setupAccent,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _genderPage() {
    return _pageLayout(
      children: [
        _stepHeader(1),
        const SizedBox(height: 24),
        const Text(
          'How do you identify?',
          style: _setupHeading,
        ),
        const SizedBox(height: 6),
        const Text(
          'Choose Male or Female. You can change this later '
          'in Edit profile.',
          style: _setupBody,
        ),
        const SizedBox(height: 18),
        _genderOption('Male'),
        const SizedBox(height: 8),
        _genderOption('Female'),
      ],
      footer: _primaryButton(
        'Continue',
        _selectedGender == null
            ? null
            : () {
                setState(() {
                  _page = 2;
                });
              },
      ),
    );
  }

  Widget _hobbyCard(_SetupHobby hobby) {
    final selected = _selectedHobbies.contains(hobby.name);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? _setupAccent : _setupBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (selected) {
              _selectedHobbies.remove(hobby.name);
            } else {
              _selectedHobbies.add(hobby.name);
            }
          });
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 150),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: hobby.color.withValues(alpha: 0.14),
                      child: Icon(
                        hobby.icon,
                        color: hobby.color,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      selected
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: selected ? _setupAccent : _setupBorder,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  hobby.name,
                  style: const TextStyle(
                    color: _setupInk,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hobby.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _setupMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hobbiesPage() {
    return _pageLayout(
      children: [
        _stepHeader(2),
        const SizedBox(height: 24),
        const Text(
          'Pick your hobbies',
          style: _setupHeading,
        ),
        const SizedBox(height: 6),
        const Text(
          'Choose at least one hobby.',
          style: _setupBody,
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 10) / 2;

            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _setupHobbies.map((hobby) {
                return SizedBox(
                  width: cardWidth,
                  child: _hobbyCard(hobby),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          '${_selectedHobbies.length} selected',
          style: _setupBody,
        ),
      ],
      footer: _backAndContinue(
        onBack: () {
          setState(() {
            _page = 1;
          });
        },
        onContinue: _selectedHobbies.isEmpty
            ? null
            : () {
                setState(() {
                  _page = 3;
                });
              },
        label: 'Continue',
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _setupBorder),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF8C847C)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: _setupAccent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _accountPage() {
    return _pageLayout(
      children: [
        const Row(
          children: [
            Icon(
              Icons.local_fire_department,
              color: _setupAccent,
            ),
            SizedBox(width: 8),
            Text(
              'HobbyStreak',
              style: TextStyle(
                color: _setupInk,
                fontFamily: 'serif',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Text(
          'Create your account',
          style: _setupHeading,
        ),
        const SizedBox(height: 6),
        const Text(
          'Preview only: this does not create an account.',
          style: _setupBody,
        ),
        const SizedBox(height: 22),
        const Text('Name', style: _setupFieldLabel),
        const SizedBox(height: 5),
        TextField(
          controller: _nameController,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: _setupInk),
          decoration: _fieldDecoration('Enter your name').copyWith(
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        const Text('Email', style: _setupFieldLabel),
        const SizedBox(height: 5),
        TextField(
          enabled: false,
          keyboardType: TextInputType.emailAddress,
          decoration: _fieldDecoration('Available when accounts are connected'),
        ),
        const SizedBox(height: 16),
        const Text('Password', style: _setupFieldLabel),
        const SizedBox(height: 5),
        TextField(
          enabled: false,
          obscureText: true,
          decoration: _fieldDecoration('Available when accounts are connected'),
        ),
        const SizedBox(height: 16),
        const Text(
          'Email, password, terms, privacy, and sign-in will be '
          'connected later.',
          style: _setupBody,
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _backAndContinue(
            onBack: () {
              setState(() {
                _page = 2;
              });
            },
            onContinue: _finishSetup,
            label: 'Continue to app',
          ),
          const SizedBox(height: 12),
          const Text(
            'Sign in will be available when accounts are connected.',
            textAlign: TextAlign.center,
            style: _setupBody,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget page;

    if (_page == 0) {
      page = _loadingPage();
    } else if (_page == 1) {
      page = _genderPage();
    } else if (_page == 2) {
      page = _hobbiesPage();
    } else {
      page = _accountPage();
    }

    return Scaffold(
      backgroundColor: _setupBackground,
      body: SafeArea(child: page),
    );
  }
}