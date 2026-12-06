import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../game/mystery_island_game.dart';

class GameScreen extends StatefulWidget {
  final MysteryIslandGame game;

  const GameScreen({
    super.key,
    required this.game,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  MysteryIslandGame get game => widget.game;

  late final Ticker _joystickTicker;

  Offset _joystickDirection = Offset.zero;
  Duration _lastTick = Duration.zero;

  static const double _joystickSize = 132;
  static const double _joystickRadius = 43;
  static const double _thumbRadius = 24;
  static const double _movementSpeed = 250;

  @override
  void initState() {
    super.initState();

    game.camera.viewport = FixedResolutionViewport(
      resolution: Vector2(390, 844),
    );

    _joystickTicker = createTicker(_onJoystickTick);
  }

  @override
  void dispose() {
    _joystickTicker.dispose();
    super.dispose();
  }

  void _onJoystickTick(Duration elapsed) {
    if (_joystickDirection == Offset.zero) {
      return;
    }

    final dt = (elapsed - _lastTick).inMicroseconds / 1000000;
    _lastTick = elapsed;

    if (dt <= 0 || dt > 0.1) return;

    game.movePlayer(
      Offset(
        _joystickDirection.dy * _movementSpeed * dt,
        -_joystickDirection.dx * _movementSpeed * dt,
      ),
    );
  }

  void _updateJoystick(Offset localPosition) {
    const center = Offset(
      _joystickSize / 2,
      _joystickSize / 2,
    );

    final difference = localPosition - center;
    final distance = difference.distance;

    if (distance < 5) {
      _joystickDirection = Offset.zero;
      return;
    }

    final limitedDistance = distance.clamp(
      0.0,
      _joystickRadius,
    );

    _joystickDirection =
        difference / distance * (limitedDistance / _joystickRadius);

    if (!_joystickTicker.isActive) {
      _lastTick = Duration.zero;
      _joystickTicker.start();
    }
  }

  void _releaseJoystick() {
    _joystickDirection = Offset.zero;

    if (_joystickTicker.isActive) {
      _joystickTicker.stop();
    }

    _lastTick = Duration.zero;
  }

  void _moveToPortal() {
    final dx = 195 - game.targetPlayer.dx;
    final dy = 175 - game.targetPlayer.dy;

    game.movePlayer(Offset(dx, dy));
  }

  Widget _buildJoystick() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (details) {
        _updateJoystick(details.localPosition);
      },
      onPanUpdate: (details) {
        _updateJoystick(details.localPosition);
      },
      onPanEnd: (_) => _releaseJoystick(),
      onPanCancel: _releaseJoystick,
      child: SizedBox(
        width: _joystickSize,
        height: _joystickSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: _joystickSize,
              height: _joystickSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF344C43).withValues(alpha: 0.72),
                    const Color(0xFF172B27).withValues(alpha: 0.88),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),

            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
            ),

            Positioned(
              left: _joystickSize / 2 -
                  _thumbRadius +
                  _joystickDirection.dx * _joystickRadius,
              top: _joystickSize / 2 -
                  _thumbRadius +
                  _joystickDirection.dy * _joystickRadius,
              child: Container(
                width: _thumbRadius * 2,
                height: _thumbRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFE2E9D9),
                      Color(0xFF8DA68D),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF075C68),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final screenHeight = constraints.maxHeight;

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: ClipRect(
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: SizedBox(
                      width: screenHeight,
                      height: screenWidth,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanUpdate: (details) {
                          game.movePlayer(
                            Offset(
                              details.delta.dy,
                              -details.delta.dx,
                            ),
                          );
                        },
                        child: GameWidget(
                          game: game,
                          backgroundBuilder: (context) {
                            return const ColoredBox(
                              color: Color(0xFF075C68),
                            );
                          },
                          loadingBuilder: (context) {
                            return const ColoredBox(
                              color: Color(0xFF075C68),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error) {
                            return ColoredBox(
                              color: const Color(0xFF301D1D),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.error_outline,
                                          color: Colors.redAccent,
                                          size: 45,
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'خطا در بارگذاری بازی',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        SelectableText(
                                          error.toString(),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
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
                ),
              ),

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
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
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

              Positioned(
                top: 18,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Center(
                    child: ValueListenableBuilder<String?>(
                      valueListenable: game.message,
                      builder: (context, message, child) {
                        if (message == null) {
                          return const SizedBox.shrink();
                        }

                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Container(
                            key: ValueKey(message),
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
                              message,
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

              Positioned(
                bottom: 14,
                left: 14,
                child: SafeArea(
                  child: _buildJoystick(),
                ),
              ),

              Positioned(
                bottom: 18,
                left: 160,
                right: 160,
                child: SafeArea(
                  child: Center(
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
                        'برای حرکت از جوی‌استیک استفاده کن',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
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
