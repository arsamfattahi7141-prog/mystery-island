import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/mystery_island_game.dart';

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
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final portraitWidth = constraints.maxHeight;
                final portraitHeight = constraints.maxWidth;

                return GestureDetector(
                  onPanUpdate: (details) {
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
                        child: GameWidget(
                          game: game,
                          backgroundBuilder: (context) {
                            return const ColoredBox(
                              color: Color(0xFF075C68),
                              child: Center(
                                child: Text(
                                  'در حال آماده‌سازی محیط بازی...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            );
                          },
                          loadingBuilder: (context) {
                            return const ColoredBox(
                              color: Color(0xFF075C68),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: 14),
                                    Text(
                                      'در حال بارگذاری بازی...',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error) {
                            return ColoredBox(
                              color: const Color(0xFF301D1D),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.error_outline,
                                          color: Colors.redAccent,
                                          size: 48,
                                        ),
                                        const SizedBox(height: 14),
                                        const Text(
                                          'خطا در اجرای محیط بازی',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 12),
                                        SelectableText(
                                          error.toString(),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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

          // دکمه‌های بازی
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
