
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/mystery_island_game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );

  runApp(const HengamApp());
}

class HengamApp extends StatelessWidget {
  const HengamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HENGAM',
      home: HengamMenu(),
    );
  }
}

class HengamMenu extends StatefulWidget {
  const HengamMenu({super.key});

  @override
  State<HengamMenu> createState() => _HengamMenuState();
}

class _HengamMenuState extends State<HengamMenu> {
  bool started = false;

  late final MysteryIslandGame game;

  @override
  void initState() {
    super.initState();
    game = MysteryIslandGame();
  }

  @override
  Widget build(BuildContext context) {
    if (started) {
      return GameScreen(game: game);
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF061C28),
                  Color(0xFF103C3A),
                  Color(0xFF071B20),
                ],
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 80,
            child: _glow(230, const Color(0xFF00D6C9)),
          ),
          Positioned(
            bottom: 20,
            right: 70,
            child: _glow(250, const Color(0xFF176D58)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 45,
                vertical: 18,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.landscape,
                          size: 75,
                          color: Color(0xFF77D8BD),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'HENGAM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 43,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 7,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'THE MYSTERIOUS ISLAND',
                          style: TextStyle(
                            color: Color(0xFF9BCBC0),
                            fontSize: 12,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'جزیره منتظر کشف رازهای توست...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                started = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF36B99A),
                              foregroundColor: const Color(0xFF06251F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'شروع ماجراجویی',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'نسخه آزمایشی 0.1.0',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Text(
              'A GAME BY AVAJ.LAB',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white38,
                letterSpacing: 2,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 100,
            spreadRadius: 35,
          ),
        ],
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  final MysteryIslandGame game;

  const GameScreen({
    super.key,
    required this.game,
  });

  void _moveToPortal() {
    if (game.size.x <= 0 || game.size.y <= 0) return;

    final dx = 195 - game.targetPlayer.dx;
    final dy = 175 - game.targetPlayer.dy;

    game.movePlayer(Offset(dx, dy));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // نقشه عمودی بازی در قاب افقی چرخانده می‌شود.
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final portraitWidth = constraints.maxHeight;
                final portraitHeight = constraints.maxWidth;

                return GestureDetector(
                  onPanUpdate: (details) {
                    // تبدیل حرکت انگشت از مختصات افقی به مختصات بازی
                    game.movePlayer(
                      Offset(
                        details.delta.dy,
                        -details.delta.dx,
                      ),
                    );
                  },
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: SizedBox(
                        width: portraitWidth,
                        height: portraitHeight,
                        child: GameWidget(game: game),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // پنل منابع
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _resourceBox(
                    Icons.forest,
                    const Color(0xFFFFC078),
                    game.wood,
                    'چوب',
                  ),
                  const SizedBox(width: 8),
                  _resourceBox(
                    Icons.landscape,
                    const Color(0xFFB8C9D0),
                    game.stone,
                    'سنگ',
                  ),
                  const SizedBox(width: 8),
                  _resourceBox(
                    Icons.diamond,
                    const Color(0xFF65E8F0),
                    game.crystal,
                    'کریستال',
                  ),
                ],
              ),
            ),
          ),

          // نمایش مأموریت
          Positioned(
            top: 72,
            left: 14,
            child: SafeArea(
              child: ValueListenableBuilder<String>(
                valueListenable: game.missionText,
                builder: (context, mission, child) {
                  return ValueListenableBuilder<int>(
                    valueListenable: game.missionProgress,
                    builder: (context, progress, child) {
                      return Container(
                        constraints: const BoxConstraints(
                          maxWidth: 250,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xE8172B27),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFF65C9A6),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'مأموریت فعلی',
                              style: TextStyle(
                                color: Color(0xFF80DDBD),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              mission,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: List.generate(3, (index) {
                                return Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: const EdgeInsets.only(
                                      right: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: index < progress
                                          ? const Color(0xFF62DDB0)
                                          : Colors.white24,
                                      borderRadius:
                                          BorderRadius.circular(5),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // پیام‌های بازی
          Positioned(
            top: 18,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Center(
                child: ValueListenableBuilder<String?>(
                  valueListenable: game.message,
                  builder: (context, text, child) {
                    if (text == null) {
                      return const SizedBox.shrink();
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        key: ValueKey(text),
                        constraints: const BoxConstraints(
                          maxWidth: 420,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xE91A3931),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF65C9A6),
                          ),
                        ),
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // دکمه‌های ساخت، جمع‌آوری و تعامل
          Positioned(
            bottom: 20,
            right: 20,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: game.canInteractWithRuins,
                    builder: (context, canInteract, child) {
                      if (!canInteract) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _actionButton(
                          icon: Icons.search,
                          label: 'بررسی خرابه‌ها',
                          color: const Color(0xFF167F78),
                          onPressed: game.interactWithRuins,
                        ),
                      );
                    },
                  ),

                  ValueListenableBuilder<bool>(
                    valueListenable: game.northernClueFound,
                    builder: (context, clueFound, child) {
                      if (!clueFound) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _actionButton(
                          icon: Icons.auto_awesome,
                          label: 'رفتن به دروازه نورانی',
                          color: const Color(0xFF6856A8),
                          onPressed: _moveToPortal,
                        ),
                      );
                    },
                  ),

                  _actionButton(
                    icon: Icons.cabin,
                    label: 'ساخت کلبه',
                    color: const Color(0xFF8A6240),
                    onPressed: game.buildCabin,
                  ),

                  const SizedBox(height: 9),

                  _actionButton(
                    icon: Icons.local_fire_department,
                    label: 'روشن‌کردن آتش',
                    color: const Color(0xFFB65C32),
                    onPressed: game.buildCampfire,
                  ),

                  const SizedBox(height: 9),

                  _actionButton(
                    icon: Icons.backpack_outlined,
                    label: 'جمع‌آوری منابع',
                    color: const Color(0xFF28664B),
                    onPressed: game.collectNearby,
                  ),
                ],
              ),
            ),
          ),

          // راهنمای کنترل
          Positioned(
            bottom: 18,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xCC172B27),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'برای حرکت، روی صفحه بکش',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 7,
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _resourceBox(
    IconData icon,
    Color color,
    ValueNotifier<int> value,
    String label,
  ) {
    return ValueListenableBuilder<int>(
      valueListenable: value,
      builder: (context, amount, child) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: const Color(0xE8172B27),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 21),
              const SizedBox(width: 7),
              Text(
                '$label: $amount',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
