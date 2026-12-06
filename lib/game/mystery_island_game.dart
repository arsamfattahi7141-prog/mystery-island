
import 'dart:convert';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MysteryIslandGame extends FlameGame {
  static const String _saveKey = 'hengam_save_v1';

  final ValueNotifier<int> wood = ValueNotifier(0);
  final ValueNotifier<int> stone = ValueNotifier(0);
  final ValueNotifier<int> crystal = ValueNotifier(0);
  final ValueNotifier<String?> message = ValueNotifier(null);

  final ValueNotifier<String> missionText =
      ValueNotifier('مأموریت: جمع‌آوری چوب و سنگ');
  final ValueNotifier<int> missionProgress = ValueNotifier(0);
  final ValueNotifier<bool> northernClueFound = ValueNotifier(false);
  final ValueNotifier<bool> canInteractWithRuins = ValueNotifier(false);
  final ValueNotifier<String> timeLabel = ValueNotifier('روز');

  Offset player = const Offset(196, 470);
  Offset targetPlayer = const Offset(196, 470);

  bool woodCollected = false;
  bool stoneCollected = false;
  bool cabinBuilt = false;
  bool campfireBuilt = false;
  bool ruinsInspected = false;
  bool hiddenIslandEntered = false;
  bool crystalCollected = false;

  // منابع اضافه جزیره
  final List<bool> _extraWoodCollected = List.filled(4, false);
  final List<bool> _extraStoneCollected = List.filled(4, false);

  static const List<Offset> _woodPositions = [
    Offset(130, 610),
    Offset(75, 570),
    Offset(285, 650),
    Offset(320, 455),
    Offset(145, 350),
  ];

  static const List<Offset> _stonePositions = [
    Offset(305, 535),
    Offset(65, 475),
    Offset(160, 445),
    Offset(315, 355),
    Offset(95, 690),
  ];

  bool _wasNearRuins = false;
  bool _wasNearGate = false;
  bool _wasNearReturnGate = false;

  double elapsed = 0;
  double messageTimer = 0;
  double _saveTimer = 0;

  bool _loaded = false;
  bool _savePending = false;
  bool _saving = false;

  bool get isMoving => _distance(player, targetPlayer) > 0.8;

  static const double dayLength = 240.0;
  double get dayPhase => (elapsed % dayLength) / dayLength;

  static const Offset _crystalPosition = Offset(195, 500);

  @override
  Color backgroundColor() => const Color(0xFF075C68);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadGame();
  }

  // -----------------------------
  // ذخیره و بارگذاری
  // -----------------------------

  Future<void> _loadGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_saveKey);

      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;

        wood.value = (data['wood'] as num?)?.toInt() ?? 0;
        stone.value = (data['stone'] as num?)?.toInt() ?? 0;
        crystal.value = (data['crystal'] as num?)?.toInt() ?? 0;

        woodCollected = data['woodCollected'] == true;
        stoneCollected = data['stoneCollected'] == true;
        cabinBuilt = data['cabinBuilt'] == true;
        campfireBuilt = data['campfireBuilt'] == true;
        ruinsInspected = data['ruinsInspected'] == true;
        crystalCollected = data['crystalCollected'] == true;
        hiddenIslandEntered = data['hiddenIslandEntered'] == true;

        final savedWood = data['extraWoodCollected'];
        if (savedWood is List) {
          for (int i = 0;
              i < math.min(savedWood.length, _extraWoodCollected.length);
              i++) {
            _extraWoodCollected[i] = savedWood[i] == true;
          }
        }

        final savedStone = data['extraStoneCollected'];
        if (savedStone is List) {
          for (int i = 0;
              i < math.min(savedStone.length, _extraStoneCollected.length);
              i++) {
            _extraStoneCollected[i] = savedStone[i] == true;
          }
        }

        northernClueFound.value = ruinsInspected;

        final savedX = (data['playerX'] as num?)?.toDouble();
        final savedY = (data['playerY'] as num?)?.toDouble();

        if (savedX != null && savedY != null) {
          player = Offset(
            savedX.clamp(48.0, 342.0),
            savedY.clamp(155.0, 700.0),
          );
          targetPlayer = player;
        }

        elapsed = (data['elapsed'] as num?)?.toDouble() ?? 0;

        _updateMission();
        _updateTimeLabel();

        _showMessage('ذخیره قبلی بازی بارگذاری شد');
      } else {
        _showMessage('به جزیره هنگام خوش آمدی!');
      }
    } catch (_) {
      _showMessage('ذخیره قبلی قابل خواندن نبود');
    }

    _loaded = true;
  }

  Future<void> _saveGame() async {
    if (!_loaded || _saving) {
      _savePending = true;
      return;
    }

    _saving = true;
    _savePending = false;

    try {
      final prefs = await SharedPreferences.getInstance();

      final data = <String, dynamic>{
        'wood': wood.value,
        'stone': stone.value,
        'crystal': crystal.value,
        'woodCollected': woodCollected,
        'stoneCollected': stoneCollected,
        'cabinBuilt': cabinBuilt,
        'campfireBuilt': campfireBuilt,
        'ruinsInspected': ruinsInspected,
        'hiddenIslandEntered': hiddenIslandEntered,
        'crystalCollected': crystalCollected,
        'extraWoodCollected': _extraWoodCollected,
        'extraStoneCollected': _extraStoneCollected,
        'playerX': player.dx,
        'playerY': player.dy,
        'elapsed': elapsed,
      };

      await prefs.setString(_saveKey, jsonEncode(data));
    } catch (_) {
      // خطای ذخیره باعث توقف بازی نمی‌شود.
    }

    _saving = false;

    if (_savePending) {
      _saveGame();
    }
  }

  void _markDirty() {
    _savePending = true;
  }

  // -----------------------------
  // شب و روز
  // -----------------------------

  void _updateTimeLabel() {
    final phase = dayPhase;

    if (phase < 0.20 || phase >= 0.82) {
      timeLabel.value = 'شب';
    } else if (phase < 0.32) {
      timeLabel.value = 'طلوع';
    } else if (phase < 0.68) {
      timeLabel.value = 'روز';
    } else {
      timeLabel.value = 'غروب';
    }
  }

  void _drawDayNight(Canvas canvas) {
    final phase = dayPhase;
    final night = (1 + math.cos((phase - 0.5) * math.pi * 2)) / 2;
    final darkness = night * 0.36;

    if (darkness > 0.01) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 390, 844),
        Paint()..color = Color.fromRGBO(5, 12, 48, darkness),
      );
    }

    final sunsetDistance = math.min(
      (phase - 0.25).abs(),
      (phase - 0.75).abs(),
    );

    final sunsetStrength =
        (1 - sunsetDistance / 0.13).clamp(0.0, 1.0);

    if (sunsetStrength > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 390, 844),
        Paint()
          ..color = Color.fromRGBO(
            255,
            115,
            65,
            sunsetStrength * 0.12,
          ),
      );
    }

    if (night > 0.35) {
      final starPaint = Paint()
        ..color = Colors.white.withValues(
          alpha: ((night - 0.35) / 0.65).clamp(0.0, 0.8),
        );

      for (int i = 0; i < 38; i++) {
        final x = ((i * 97 + 23) % 390).toDouble();
        final y = ((i * 61 + 17) % 260).toDouble();
        final twinkle = 1.0 + math.sin(elapsed * 2 + i) * 0.5;

        canvas.drawCircle(
          Offset(x, y),
          1.1 * twinkle,
          starPaint,
        );
      }
    }

    if (night > 0.45) {
      canvas.drawCircle(
        const Offset(320, 95),
        17,
        Paint()
          ..color = const Color(0xFFDCEBFF).withValues(
            alpha: (night * 0.85).clamp(0.0, 0.85),
          ),
      );

      canvas.drawCircle(
        const Offset(326, 89),
        15,
        Paint()..color = const Color(0xFF075C68),
      );
    }
  }

  // -----------------------------
  // حرکت بازیکن
  // -----------------------------

  void movePlayer(Offset delta) {
    if (size.x <= 0 || size.y <= 0) return;

    final dx = delta.dx * 390 / size.x;
    final dy = delta.dy * 844 / size.y;

    targetPlayer = Offset(
      (targetPlayer.dx + dx).clamp(48.0, 342.0).toDouble(),
      (targetPlayer.dy + dy).clamp(155.0, 700.0).toDouble(),
    );

    _markDirty();
  }

  void _showMessage(String text) {
    message.value = text;
    messageTimer = 2.5;
  }

  // -----------------------------
  // مأموریت‌ها
  // -----------------------------

  void _updateMission() {
    if (hiddenIslandEntered) {
      if (crystalCollected) {
        missionProgress.value = 3;
        missionText.value = 'مأموریت: کریستال باستانی پیدا شد!';
      } else {
        missionProgress.value = 2;
        missionText.value = 'مأموریت: پیدا کردن کریستال باستانی';
      }
      return;
    }

    if (!woodCollected || !stoneCollected) {
      missionProgress.value = 0;
      missionText.value = 'مأموریت: جمع‌آوری چوب و سنگ';
      return;
    }

    if (!cabinBuilt) {
      missionProgress.value = 1;
      missionText.value = 'مأموریت: ساخت پناهگاه';
      return;
    }

    if (!northernClueFound.value) {
      missionProgress.value = 2;
      missionText.value = 'مأموریت: جست‌وجوی خرابه‌های شمالی';
      return;
    }

    missionProgress.value = 3;
    missionText.value = 'مأموریت اول انجام شد؛ دروازه را پیدا کن';
  }

  // -----------------------------
  // تعامل با خرابه‌ها
  // -----------------------------

  void _updateRuinsInteractionAvailability() {
    if (hiddenIslandEntered || !cabinBuilt || ruinsInspected) {
      canInteractWithRuins.value = false;
      _wasNearRuins = false;
      return;
    }

    const ruinsPosition = Offset(252, 355);
    final isNear = _distance(player, ruinsPosition) < 70;

    canInteractWithRuins.value = isNear;

    if (isNear && !_wasNearRuins) {
      _showMessage('برای بررسی خرابه‌ها، دکمه تعامل را بزن');
    }

    _wasNearRuins = isNear;
  }

  void interactWithRuins() {
    if (!cabinBuilt) {
      _showMessage('اول باید پناهگاه خودت را بسازی');
      return;
    }

    if (ruinsInspected) {
      _showMessage('این نشانه را قبلاً بررسی کرده‌ای');
      return;
    }

    const ruinsPosition = Offset(252, 355);

    if (_distance(player, ruinsPosition) >= 70) {
      _showMessage('به خرابه‌های شمالی نزدیک شو');
      return;
    }

    ruinsInspected = true;
    northernClueFound.value = true;
    canInteractWithRuins.value = false;

    _updateMission();
    _markDirty();

    _showMessage(
      'روی سنگ نوشته شده: «نور، راه جزیره پنهان را نشان می‌دهد...»',
    );
    messageTimer = 5.0;
  }

  // -----------------------------
  // ورود و خروج از جزیره پنهان
  // -----------------------------

  void _updateGateInteraction() {
    if (!ruinsInspected || hiddenIslandEntered) {
      _wasNearGate = false;
      return;
    }

    const gatePosition = Offset(195, 175);
    final nearGate = _distance(player, gatePosition) < 38;

    if (nearGate && !_wasNearGate) {
      hiddenIslandEntered = true;
      player = const Offset(195, 665);
      targetPlayer = player;
      _updateMission();
      _markDirty();
      _showMessage('به جزیره پنهان خوش آمدی!');
    }

    _wasNearGate = nearGate;
  }

  void _updateReturnGate() {
    if (!hiddenIslandEntered) {
      _wasNearReturnGate = false;
      return;
    }

    const returnPosition = Offset(195, 175);
    final nearReturn = _distance(player, returnPosition) < 38;

    if (nearReturn && !_wasNearReturnGate) {
      hiddenIslandEntered = false;
      player = const Offset(195, 220);
      targetPlayer = player;
      _updateMission();
      _markDirty();
      _showMessage('به جزیره اصلی برگشتی');
    }

    _wasNearReturnGate = nearReturn;
  }

  // -----------------------------
  // جمع‌آوری منابع و کریستال
  // -----------------------------

  void collectNearby() {
    if (hiddenIslandEntered) {
      if (!crystalCollected &&
          _distance(targetPlayer, _crystalPosition) < 75) {
        crystalCollected = true;
        crystal.value += 1;

        _updateMission();
        _markDirty();

        _showMessage('کریستال باستانی به دست آمد!');
        messageTimer = 5.0;
        return;
      }

      if (crystalCollected) {
        _showMessage('کریستال باستانی را قبلاً برداشته‌ای');
      } else {
        _showMessage('به کریستال درخشان نزدیک‌تر شو');
      }
      return;
    }

    bool collectedSomething = false;

    // چوب اصلی
    if (!woodCollected &&
        _distance(targetPlayer, _woodPositions[0]) < 65) {
      woodCollected = true;
      wood.value += 3;
      collectedSomething = true;
      _showMessage('۳ واحد چوب جمع‌آوری شد');
    }

    // چوب‌های اضافه
    for (int i = 0; i < _extraWoodCollected.length; i++) {
      if (!_extraWoodCollected[i] &&
          _distance(targetPlayer, _woodPositions[i + 1]) < 55) {
        _extraWoodCollected[i] = true;
        wood.value += 2;
        collectedSomething = true;
        _showMessage('۲ واحد چوب جمع‌آوری شد');
        break;
      }
    }

    // سنگ اصلی
    if (!stoneCollected &&
        _distance(targetPlayer, _stonePositions[0]) < 65) {
      stoneCollected = true;
      stone.value += 2;
      collectedSomething = true;
      _showMessage('۲ واحد سنگ جمع‌آوری شد');
    }

    // سنگ‌های اضافه
    for (int i = 0; i < _extraStoneCollected.length; i++) {
      if (!_extraStoneCollected[i] &&
          _distance(targetPlayer, _stonePositions[i + 1]) < 55) {
        _extraStoneCollected[i] = true;
        stone.value += 2;
        collectedSomething = true;
        _showMessage('۲ واحد سنگ جمع‌آوری شد');
        break;
      }
    }

    if (collectedSomething) {
      _updateMission();
      _markDirty();
    } else {
      _showMessage('به چوب یا سنگ نزدیک‌تر شو');
    }
  }

  // -----------------------------
  // ساخت‌وساز
  // -----------------------------

  void buildCabin() {
    if (hiddenIslandEntered) {
      _showMessage('در این منطقه هنوز امکان ساخت‌وساز فعال نیست');
      return;
    }

    if (cabinBuilt) {
      _showMessage('کلبه قبلاً ساخته شده است');
      return;
    }

    if (wood.value < 3 || stone.value < 2) {
      _showMessage('برای ساخت کلبه ۳ چوب و ۲ سنگ لازم است');
      return;
    }

    wood.value -= 3;
    stone.value -= 2;
    cabinBuilt = true;

    _updateMission();
    _markDirty();

    _showMessage('کلبه ساخته شد! حالا خرابه‌های شمالی را پیدا کن');
  }

  void buildCampfire() {
    if (hiddenIslandEntered) {
      _showMessage('در این منطقه هنوز امکان ساخت‌وساز فعال نیست');
      return;
    }

    if (campfireBuilt) {
      _showMessage('آتش قبلاً ساخته شده است');
      return;
    }

    if (wood.value < 2) {
      _showMessage('برای ساخت آتش ۲ چوب لازم است');
      return;
    }

    wood.value -= 2;
    campfireBuilt = true;

    _markDirty();
    _showMessage('آتش روشن شد!');
  }

  // -----------------------------
  // به‌روزرسانی بازی
  // -----------------------------

  @override
  void update(double dt) {
    super.update(dt);

    elapsed += dt;
    _saveTimer += dt;

    _updateTimeLabel();

    final difference = targetPlayer - player;

    if (difference.distance > 0.5) {
      final amount = (dt * 9).clamp(0.0, 1.0);
      player = player + difference * amount;
    } else {
      player = targetPlayer;
    }

    _updateRuinsInteractionAvailability();
    _updateGateInteraction();
    _updateReturnGate();

    if (messageTimer > 0) {
      messageTimer -= dt;

      if (messageTimer <= 0) {
        message.value = null;
      }
    }

    if (_saveTimer >= 8) {
      _saveTimer = 0;
      if (_loaded) _saveGame();
    }
  }

  double _distance(Offset a, Offset b) {
    return math.sqrt(
      math.pow(a.dx - b.dx, 2) +
          math.pow(a.dy - b.dy, 2),
    );
  }

  // -----------------------------
  // رسم صحنه اصلی و جزیره پنهان
  // -----------------------------

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0 || size.y <= 0) return;

    canvas.save();
    canvas.scale(size.x / 390, size.y / 844);

    if (hiddenIslandEntered) {
      _drawHiddenIsland(canvas);
    } else {
      _drawOcean(canvas);
      _drawIsland(canvas);
      _drawBeachDetails(canvas);
      _drawForest(canvas);
      _drawRuins(canvas);
      _drawHiddenPath(canvas);
      _drawGate(canvas);
      _drawResources(canvas);
      _drawBuildings(canvas);
    }

    _drawPlayer(canvas);
    _drawAtmosphere(canvas);
    _drawDayNight(canvas);

    canvas.restore();
  }

  void _drawOcean(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      Paint()..color = const Color(0xFF075C68),
    );

    final wavePaint = Paint()
      ..color = const Color(0xFF62D9D0).withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < 22; i++) {
      final x = (i * 73.0) % 390;
      final y = (i * 91.0 + elapsed * 18) % 844;

      canvas.drawArc(
        Rect.fromLTWH(x, y, 35, 10),
        0,
        math.pi,
        false,
        wavePaint,
      );
    }

    canvas.drawOval(
      const Rect.fromLTWH(15, 150, 360, 580),
      Paint()..color = const Color(0xFF003D4A).withValues(alpha: 0.25),
    );
  }

  void _drawIsland(Canvas canvas) {
    final shadow = Paint()
      ..color = const Color(0xFF002D2C).withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);

    final islandShadow = Path()
      ..moveTo(195, 110)
      ..cubicTo(330, 100, 390, 220, 380, 420)
      ..cubicTo(395, 610, 300, 760, 180, 755)
      ..cubicTo(40, 750, 5, 600, 12, 405)
      ..cubicTo(0, 220, 70, 115, 195, 110)
      ..close();

    canvas.drawPath(islandShadow, shadow);

    final beach = Path()
      ..moveTo(195, 100)
      ..cubicTo(325, 90, 385, 205, 378, 405)
      ..cubicTo(395, 605, 300, 755, 180, 748)
      ..cubicTo(48, 750, 8, 610, 15, 410)
      ..cubicTo(5, 220, 75, 110, 195, 100)
      ..close();

    canvas.drawPath(beach, Paint()..color = const Color(0xFFE7C68B));

    final innerBeach = Path()
      ..moveTo(195, 117)
      ..cubicTo(315, 108, 367, 220, 360, 410)
      ..cubicTo(375, 590, 290, 730, 182, 730)
      ..cubicTo(65, 725, 30, 590, 32, 410)
      ..cubicTo(24, 230, 85, 130, 195, 117)
      ..close();

    canvas.drawPath(
      innerBeach,
      Paint()..color = const Color(0xFFB88C58),
    );

    final grass = Path()
      ..moveTo(190, 133)
      ..cubicTo(300, 115, 357, 225, 350, 405)
      ..cubicTo(365, 575, 285, 710, 183, 710)
      ..cubicTo(65, 705, 40, 570, 43, 408)
      ..cubicTo(32, 235, 88, 145, 190, 133)
      ..close();

    canvas.drawPath(grass, Paint()..color = const Color(0xFF397D45));

    canvas.drawPath(
      grass,
      Paint()
        ..color = const Color(0xFF86B75B).withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  void _drawBeachDetails(Canvas canvas) {
    final sand = Paint()..color = const Color(0xFFFFE1A5);

    for (int i = 0; i < 55; i++) {
      final x = ((i * 47) % 350 + 20).toDouble();
      final y = ((i * 83) % 620 + 115).toDouble();
      canvas.drawCircle(Offset(x, y), 1.4, sand);
    }

    final foam = Paint()
      ..color = const Color(0xFFD8FFF0).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawArc(
      const Rect.fromLTWH(25, 180, 330, 510),
      0.2,
      2.8,
      false,
      foam,
    );
  }

  void _drawForest(Canvas canvas) {
    final trees = [
      [100.0, 230.0, 1.0],
      [155.0, 190.0, 1.15],
      [245.0, 210.0, 1.0],
      [300.0, 300.0, 0.9],
      [90.0, 390.0, 0.85],
      [285.0, 430.0, 1.1],
      [120.0, 555.0, 1.0],
      [250.0, 600.0, 0.9],
      [185.0, 660.0, 0.8],
      [65.0, 300.0, 0.65],
      [325.0, 520.0, 0.7],
      [200.0, 245.0, 0.65],
    ];

    for (final tree in trees) {
      _drawTree(canvas, tree[0], tree[1], tree[2]);
    }
  }

  void _drawTree(Canvas canvas, double x, double y, double scale) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scale);

    canvas.drawOval(
      const Rect.fromLTWH(-23, 18, 46, 17),
      Paint()..color = const Color(0xFF173E2C),
    );

    canvas.drawRect(
      const Rect.fromLTWH(-5, 0, 10, 28),
      Paint()..color = const Color(0xFF76502F),
    );

    canvas.drawCircle(
      const Offset(0, -7),
      25,
      Paint()..color = const Color(0xFF17452E),
    );

    canvas.drawCircle(
      const Offset(-12, -14),
      17,
      Paint()..color = const Color(0xFF286B3D),
    );

    canvas.drawCircle(
      const Offset(12, -17),
      17,
      Paint()..color = const Color(0xFF438B4D),
    );

    canvas.drawCircle(
      const Offset(-2, -24),
      11,
      Paint()..color = const Color(0xFF69A957),
    );

    canvas.restore();
  }

  void _drawRuins(Canvas canvas) {
    final shadow = Paint()
      ..color = const Color(0xFF142D27).withValues(alpha: 0.5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(201, 345, 105, 55),
        const Radius.circular(7),
      ),
      shadow,
    );

    final darkStone = Paint()..color = const Color(0xFF777968);
    final stone = Paint()..color = const Color(0xFFB5AE91);
    final highlight = Paint()..color = const Color(0xFFD4C8A4);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(205, 330, 95, 55),
        const Radius.circular(5),
      ),
      darkStone,
    );

    canvas.drawRect(
      const Rect.fromLTWH(215, 305, 15, 80),
      stone,
    );

    canvas.drawRect(
      const Rect.fromLTWH(270, 305, 15, 80),
      stone,
    );

    canvas.drawRect(
      const Rect.fromLTWH(210, 300, 80, 13),
      stone,
    );

    canvas.drawRect(
      const Rect.fromLTWH(215, 302, 70, 4),
      highlight,
    );

    canvas.drawRect(
      const Rect.fromLTWH(250, 345, 5, 40),
      Paint()..color = const Color(0xFF373F35),
    );

    canvas.drawCircle(
      const Offset(252, 355),
      5,
      Paint()..color = const Color(0xFF49C7B1),
    );

    if (northernClueFound.value) {
      final clueGlow = Paint()
        ..color = const Color(0xFF49E6D0).withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);

      canvas.drawCircle(
        const Offset(252, 355),
        17 + math.sin(elapsed * 4) * 3,
        clueGlow,
      );

      canvas.drawCircle(
        const Offset(252, 355),
        7,
        Paint()..color = const Color(0xFF7CFFF0),
      );
    }
  }

  void _drawHiddenPath(Canvas canvas) {
    if (!ruinsInspected) return;

    final path = Path()
      ..moveTo(252, 355)
      ..cubicTo(220, 300, 165, 250, 195, 175);

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF38E8D0).withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF7CFFF0).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    for (int i = 0; i < 7; i++) {
      final t = i / 6;
      final x = 252 + (195 - 252) * t;
      final y = 355 + (175 - 355) * t;
      final pulse = 3 + math.sin(elapsed * 4 + i) * 1.5;

      canvas.drawCircle(
        Offset(x, y),
        pulse + 5,
        Paint()
          ..color = const Color(0xFF42EBD6).withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );

      canvas.drawCircle(
        Offset(x, y),
        pulse,
        Paint()..color = const Color(0xFFB4FFF4),
      );
    }
  }

  void _drawGate(Canvas canvas) {
    if (!ruinsInspected) return;

    final pulse = 1 + math.sin(elapsed * 3) * 0.12;

    final glow = Paint()
      ..color = const Color(0xFF38E8D0).withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(
      const Offset(195, 177),
      42 * pulse,
      glow,
    );

    final stonePaint = Paint()..color = const Color(0xFF8F987F);
    final edgePaint = Paint()
      ..color = const Color(0xFFD0CBA9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(164, 143, 13, 54),
        const Radius.circular(5),
      ),
      stonePaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(213, 143, 13, 54),
        const Radius.circular(5),
      ),
      stonePaint,
    );

    final arch = Path()
      ..moveTo(170, 150)
      ..quadraticBezierTo(195, 110, 220, 150);

    canvas.drawPath(arch, edgePaint);

    final portal = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFB5FFF3),
          Color(0xFF25BBAE),
          Color(0xFF075C68),
        ],
      ).createShader(const Rect.fromLTWH(177, 150, 36, 43));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(179, 151, 32, 43),
        const Radius.circular(15),
      ),
      portal,
    );

    canvas.drawCircle(
      const Offset(195, 175),
      5 + math.sin(elapsed * 5) * 2,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  // -----------------------------
  // منابع جزیره
  // -----------------------------

  void _drawResources(Canvas canvas) {
    if (!woodCollected) {
      _drawWood(canvas, _woodPositions[0].dx, _woodPositions[0].dy);
    }

    for (int i = 0; i < _extraWoodCollected.length; i++) {
      if (!_extraWoodCollected[i]) {
        final position = _woodPositions[i + 1];
        _drawWood(canvas, position.dx, position.dy);
      }
    }

    if (!stoneCollected) {
      _drawRock(
        canvas,
        _stonePositions[0].dx,
        _stonePositions[0].dy,
      );
    }

    for (int i = 0; i < _extraStoneCollected.length; i++) {
      if (!_extraStoneCollected[i]) {
        final position = _stonePositions[i + 1];
        _drawRock(canvas, position.dx, position.dy);
      }
    }
  }

  void _drawWood(Canvas canvas, double x, double y) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(-0.3);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-19, -6, 38, 12),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF75401F),
    );

    canvas.drawCircle(
      const Offset(-17, 0),
      6,
      Paint()..color = const Color(0xFFD49A5B),
    );

    canvas.drawRect(
      const Rect.fromLTWH(-4, -5, 18, 2),
      Paint()..color = const Color(0xFFCB8C4B),
    );

    canvas.restore();
  }

  void _drawRock(Canvas canvas, double x, double y) {
    canvas.drawOval(
      Rect.fromLTWH(x - 15, y - 10, 30, 20),
      Paint()..color = const Color(0xFF697E78),
    );

    canvas.drawOval(
      Rect.fromLTWH(x - 8, y - 9, 12, 7),
      Paint()..color = const Color(0xFFC1D0B8),
    );
  }

  // -----------------------------
  // ساختمان‌ها
  // -----------------------------

  void _drawBuildings(Canvas canvas) {
    if (cabinBuilt) _drawCabin(canvas, 105, 470);
    if (campfireBuilt) _drawCampfire(canvas, 245, 565);
  }

  void _drawCabin(Canvas canvas, double x, double y) {
    canvas.drawOval(
      Rect.fromLTWH(x - 35, y + 32, 105, 18),
      Paint()..color = const Color(0xFF183D2B).withValues(alpha: 0.5),
    );

    canvas.drawRect(
      Rect.fromLTWH(x - 25, y, 85, 43),
      Paint()..color = const Color(0xFF9A673F),
    );

    final woodLine = Paint()
      ..color = const Color(0xFF634126)
      ..strokeWidth = 3;

    for (int i = 1; i < 5; i++) {
      canvas.drawLine(
        Offset(x - 25, y + i * 8.0),
        Offset(x + 60, y + i * 8.0),
        woodLine,
      );
    }

    final roof = Path()
      ..moveTo(x - 35, y + 3)
      ..lineTo(x + 17, y - 38)
      ..lineTo(x + 70, y + 3)
      ..close();

    canvas.drawPath(roof, Paint()..color = const Color(0xFF553D32));

    canvas.drawPath(
      roof,
      Paint()
        ..color = const Color(0xFFB27B4B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.drawRect(
      Rect.fromLTWH(x + 7, y + 15, 20, 28),
      Paint()..color = const Color(0xFF493329),
    );

    canvas.drawCircle(
      Offset(x + 23, y + 29),
      2,
      Paint()..color = const Color(0xFFFFD37C),
    );
  }

  void _drawCampfire(Canvas canvas, double x, double y) {
    final glow = Paint()
      ..color = const Color(0xFFFF8C32).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(
      Offset(x, y),
      38 + math.sin(elapsed * 5) * 3,
      glow,
    );

    final woodPaint = Paint()
      ..color = const Color(0xFF704329)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(x - 16, y + 9),
      Offset(x + 16, y - 5),
      woodPaint,
    );

    canvas.drawLine(
      Offset(x - 15, y - 5),
      Offset(x + 15, y + 9),
      woodPaint,
    );

    final flameHeight = 24 + math.sin(elapsed * 9) * 4;

    final flame = Path()
      ..moveTo(x, y - flameHeight)
      ..quadraticBezierTo(x + 17, y - 8, x + 5, y + 7)
      ..quadraticBezierTo(x, y + 12, x - 5, y + 7)
      ..quadraticBezierTo(x - 17, y - 8, x, y - flameHeight)
      ..close();

    canvas.drawPath(
      flame,
      Paint()..color = const Color(0xFFFFA52E),
    );

    canvas.drawCircle(
      Offset(x, y - 7),
      6,
      Paint()..color = const Color(0xFFFFE69A),
    );
  }

  // -----------------------------
  // طراحی منطقه دوم
  // -----------------------------

  void _drawHiddenIsland(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      Paint()..color = const Color(0xFF092F48),
    );

    final waterGlow = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF167F82),
          Color(0xFF092F48),
        ],
      ).createShader(const Rect.fromLTWH(0, 0, 390, 844));

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      waterGlow,
    );

    final island = Path()
      ..moveTo(195, 130)
      ..cubicTo(320, 100, 370, 230, 355, 410)
      ..cubicTo(370, 610, 290, 750, 190, 745)
      ..cubicTo(75, 750, 25, 600, 35, 410)
      ..cubicTo(20, 230, 75, 130, 195, 130)
      ..close();

    canvas.drawPath(
      island,
      Paint()..color = const Color(0xFFB89C68),
    );

    final grass = Path()
      ..moveTo(195, 150)
      ..cubicTo(305, 125, 345, 240, 335, 410)
      ..cubicTo(350, 590, 275, 715, 190, 715)
      ..cubicTo(95, 715, 50, 580, 50, 410)
      ..cubicTo(40, 245, 95, 155, 195, 150)
      ..close();

    canvas.drawPath(
      grass,
      Paint()..color = const Color(0xFF214D43),
    );

    final trees = [
      [95.0, 260.0, 1.2],
      [150.0, 215.0, 1.0],
      [275.0, 250.0, 1.1],
      [310.0, 390.0, 0.9],
      [80.0, 430.0, 1.0],
      [280.0, 570.0, 1.1],
      [125.0, 620.0, 0.9],
    ];

    for (final tree in trees) {
      _drawTree(canvas, tree[0], tree[1], tree[2]);
    }

    final ruinGlow = Paint()
      ..color = const Color(0xFF52E9D5).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);

    canvas.drawCircle(const Offset(195, 410), 65, ruinGlow);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(145, 365, 100, 85),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF777E70),
    );

    canvas.drawRect(
      const Rect.fromLTWH(158, 340, 16, 110),
      Paint()..color = const Color(0xFFB4AA8A),
    );

    canvas.drawRect(
      const Rect.fromLTWH(216, 340, 16, 110),
      Paint()..color = const Color(0xFFB4AA8A),
    );

    canvas.drawRect(
      const Rect.fromLTWH(150, 337, 90, 13),
      Paint()..color = const Color(0xFFD4C8A4),
    );

    canvas.drawCircle(
      const Offset(195, 405),
      13 + math.sin(elapsed * 4) * 3,
      Paint()..color = const Color(0xFF8FFFF0),
    );

    if (!crystalCollected) {
      _drawAncientCrystal(canvas);
    } else {
      _drawCrystalBase(canvas);
    }

    final returnGlow = Paint()
      ..color = const Color(0xFF46E9D5).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    canvas.drawCircle(const Offset(195, 175), 34, returnGlow);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(177, 155, 36, 42),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFF5BE7D6),
    );

    for (int i = 0; i < 9; i++) {
      final x = 85.0 + i * 27;
      final y = 525.0 + math.sin(elapsed * 2 + i) * 7;

      canvas.drawCircle(
        Offset(x, y),
        3,
        Paint()..color = const Color(0xFF7CFFF0),
      );
    }

    _drawHiddenIslandText(canvas);
  }

  void _drawAncientCrystal(Canvas canvas) {
    final pulse = 1 + math.sin(elapsed * 3.5) * 0.12;

    final glow = Paint()
      ..color = const Color(0xFF63F5FF).withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);

    canvas.drawCircle(
      _crystalPosition,
      35 * pulse,
      glow,
    );

    final shadow = Paint()
      ..color = const Color(0xFF031C29).withValues(alpha: 0.5);

    canvas.drawOval(
      Rect.fromCenter(
        center: _crystalPosition.translate(0, 19),
        width: 43,
        height: 12,
      ),
      shadow,
    );

    final crystalPath = Path()
      ..moveTo(195, 464)
      ..lineTo(211, 490)
      ..lineTo(205, 525)
      ..lineTo(185, 525)
      ..lineTo(179, 490)
      ..close();

    canvas.drawPath(
      crystalPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE6FFFF),
            Color(0xFF65F2EE),
            Color(0xFF168DBB),
          ],
        ).createShader(const Rect.fromLTWH(179, 464, 32, 61)),
    );

    canvas.drawPath(
      crystalPath,
      Paint()
        ..color = const Color(0xFFBFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.drawLine(
      const Offset(195, 469),
      const Offset(195, 520),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 2,
    );

    for (int i = 0; i < 5; i++) {
      final angle = elapsed * 1.5 + i * math.pi * 2 / 5;
      final x = 195 + math.cos(angle) * 29;
      final y = 496 + math.sin(angle) * 29;

      canvas.drawCircle(
        Offset(x, y),
        2.2,
        Paint()..color = const Color(0xFFBFFFFF),
      );
    }
  }

  void _drawCrystalBase(Canvas canvas) {
    canvas.drawCircle(
      _crystalPosition,
      22,
      Paint()
        ..color = const Color(0xFF65E8E0).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: _crystalPosition.translate(0, 15),
        width: 36,
        height: 10,
      ),
      Paint()..color = const Color(0xFF527C75),
    );
  }

  void _drawHiddenIslandText(Canvas canvas) {
    final titlePainter = TextPainter(
      text: const TextSpan(
        text: 'THE HIDDEN ISLAND',
        style: TextStyle(
          color: Color(0xFFB4FFF2),
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    titlePainter.paint(
      canvas,
      Offset((390 - titlePainter.width) / 2, 95),
    );

    final subtitle = crystalCollected
        ? 'کریستال باستانی کشف شد'
        : 'کریستال باستانی را در مرکز جزیره پیدا کن';

    final subtitlePainter = TextPainter(
      text: TextSpan(
        text: subtitle,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    subtitlePainter.paint(
      canvas,
      Offset((390 - subtitlePainter.width) / 2, 115),
    );

    final hintPainter = TextPainter(
      text: const TextSpan(
        text: 'برای بازگشت، به دروازه نورانی شمال برو',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    hintPainter.paint(
      canvas,
      Offset((390 - hintPainter.width) / 2, 765),
    );
  }

  // -----------------------------
  // بازیکن
  // -----------------------------

  void _drawPlayer(Canvas canvas) {
    final walking = isMoving;
    final bob = walking ? math.sin(elapsed * 13) * 2.5 : 0.0;
    final legSwing = walking ? math.sin(elapsed * 13) * 5 : 0.0;

    final x = player.dx;
    final y = player.dy + bob;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, player.dy + 15),
        width: 38,
        height: 13,
      ),
      Paint()..color = const Color(0xFF183C32),
    );

    final legPaint = Paint()
      ..color = const Color(0xFF182B40)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(x - 6, y + 8),
      Offset(x - 7 - legSwing, y + 18),
      legPaint,
    );

    canvas.drawLine(
      Offset(x + 6, y + 8),
      Offset(x + 7 + legSwing, y + 18),
      legPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 13, y - 20, 27, 35),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF263B59),
    );

    canvas.drawRect(
      Rect.fromLTWH(x - 3, y - 15, 6, 25),
      Paint()..color = const Color(0xFF456C80),
    );

    canvas.drawCircle(
      Offset(x, y - 26),
      13,
      Paint()..color = const Color(0xFFE9B98A),
    );

    canvas.drawArc(
      Rect.fromLTWH(x - 13, y - 40, 26, 22),
      math.pi,
      math.pi,
      false,
      Paint()..color = const Color(0xFF34251D),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 10, y - 12, 9, 19),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF9A693D),
    );
  }

  // -----------------------------
  // نور و فضای محیط
  // -----------------------------

  void _drawAtmosphere(Canvas canvas) {
    final light = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFB6F4D5).withValues(alpha: 0.10),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(80, 180, 230, 450));

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      light,
    );

    final vignette = Paint()
      ..shader = const RadialGradient(
        colors: [
          Colors.transparent,
          Color(0x6600161B),
        ],
        stops: [0.55, 1],
      ).createShader(const Rect.fromLTWH(0, 0, 390, 844));

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      vignette,
    );
  }
}
