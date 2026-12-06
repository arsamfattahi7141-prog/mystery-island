
import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class MysteryIslandGame extends FlameGame {
  final ValueNotifier<int> wood = ValueNotifier(0);
  final ValueNotifier<int> stone = ValueNotifier(0);

  Offset player = const Offset(196, 470);

  bool woodCollected = false;
  bool stoneCollected = false;

  @override
  Color backgroundColor() => const Color(0xFF087F8C);

  void movePlayer(Offset delta) {
    if (size.x <= 0 || size.y <= 0) return;

    final dx = delta.dx * 390 / size.x;
    final dy = delta.dy * 844 / size.y;

    player = Offset(
      (player.dx + dx).clamp(48.0, 342.0),
      (player.dy + dy).clamp(155.0, 700.0),
    );
  }

  void collectNearby() {
    if (!woodCollected &&
        _distance(player, const Offset(130, 610)) < 65) {
      woodCollected = true;
      wood.value += 3;
    }

    if (!stoneCollected &&
        _distance(player, const Offset(305, 535)) < 65) {
      stoneCollected = true;
      stone.value += 2;
    }
  }

  double _distance(Offset a, Offset b) {
    return math.sqrt(
      math.pow(a.dx - b.dx, 2) +
      math.pow(a.dy - b.dy, 2),
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0 || size.y <= 0) return;

    canvas.save();
    canvas.scale(size.x / 390, size.y / 844);

    final water = Paint()..color = const Color(0xFF087F8C);
    final wave = Paint()
      ..color = const Color(0xFF42C6C1).withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 844),
      water,
    );

    for (int i = 0; i < 13; i++) {
      final y = 55.0 + i * 58;
      canvas.drawArc(
        Rect.fromLTWH(12 + (i % 3) * 90, y, 65, 18),
        0,
        3.14,
        false,
        wave,
      );
    }

    final shadow = Paint()
      ..color = const Color(0xFF064B50).withValues(alpha: 0.45);

    canvas.drawOval(
      const Rect.fromLTWH(20, 125, 365, 620),
      shadow,
    );

    final beach = Path()
      ..moveTo(195, 100)
      ..cubicTo(325, 90, 385, 205, 378, 405)
      ..cubicTo(395, 605, 300, 755, 180, 748)
      ..cubicTo(48, 750, 8, 610, 15, 410)
      ..cubicTo(5, 220, 75, 110, 195, 100)
      ..close();

    canvas.drawPath(
      beach,
      Paint()..color = const Color(0xFFE9C98A),
    );

    final land = Path()
      ..moveTo(190, 133)
      ..cubicTo(300, 115, 357, 225, 350, 405)
      ..cubicTo(365, 575, 285, 710, 183, 710)
      ..cubicTo(65, 705, 40, 570, 43, 408)
      ..cubicTo(32, 235, 88, 145, 190, 133)
      ..close();

    canvas.drawPath(
      land,
      Paint()..color = const Color(0xFF397D45),
    );

    final grass = Paint()
      ..color = const Color(0xFF64A84F).withValues(alpha: 0.65);

    canvas.drawOval(
      const Rect.fromLTWH(72, 230, 115, 65),
      grass,
    );
    canvas.drawOval(
      const Rect.fromLTWH(220, 500, 100, 75),
      grass,
    );

    _drawTree(canvas, 100, 230, 1.0);
    _drawTree(canvas, 155, 190, 1.15);
    _drawTree(canvas, 245, 210, 1.0);
    _drawTree(canvas, 300, 300, 0.9);
    _drawTree(canvas, 90, 390, 0.85);
    _drawTree(canvas, 285, 430, 1.1);
    _drawTree(canvas, 120, 555, 1.0);
    _drawTree(canvas, 250, 600, 0.9);
    _drawTree(canvas, 185, 660, 0.8);

    // Ancient ruins
    final stonePaint = Paint()..color = const Color(0xFFAAA58D);
    final darkStone = Paint()..color = const Color(0xFF777968);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(205, 330, 95, 55),
        const Radius.circular(5),
      ),
      darkStone,
    );

    canvas.drawRect(
      const Rect.fromLTWH(215, 305, 15, 80),
      stonePaint,
    );
    canvas.drawRect(
      const Rect.fromLTWH(270, 305, 15, 80),
      stonePaint,
    );
    canvas.drawRect(
      const Rect.fromLTWH(210, 300, 80, 13),
      stonePaint,
    );

    // Collectible resources
    if (!woodCollected) {
      _drawWood(canvas, 130, 610);
    }

    if (!stoneCollected) {
      _drawRock(canvas, 305, 535);
    }

    _drawRock(canvas, 65, 475);
    _drawRock(canvas, 160, 445);

    // Player shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(player.dx, player.dy + 15),
        width: 38,
        height: 13,
      ),
      Paint()..color = const Color(0xFF183C32),
    );

    // Player body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(player.dx - 13, player.dy - 20, 27, 35),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF263B59),
    );

    // Player head
    canvas.drawCircle(
      Offset(player.dx, player.dy - 26),
      13,
      Paint()..color = const Color(0xFFE9B98A),
    );

    // Hair
    canvas.drawArc(
      Rect.fromLTWH(player.dx - 13, player.dy - 40, 26, 22),
      3.14,
      3.14,
      false,
      Paint()..color = const Color(0xFF34251D),
    );

    canvas.restore();
  }

  void _drawTree(Canvas canvas, double x, double y, double scale) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scale);

    canvas.drawOval(
      const Rect.fromLTWH(-17, 15, 34, 15),
      Paint()..color = const Color(0xFF245D38),
    );

    canvas.drawRect(
      const Rect.fromLTWH(-5, 0, 10, 25),
      Paint()..color = const Color(0xFF795335),
    );

    canvas.drawCircle(
      const Offset(0, -7),
      23,
      Paint()..color = const Color(0xFF174E35),
    );

    canvas.drawCircle(
      const Offset(-10, -13),
      15,
      Paint()..color = const Color(0xFF286B3D),
    );

    canvas.drawCircle(
      const Offset(10, -15),
      15,
      Paint()..color = const Color(0xFF43864A),
    );

    canvas.restore();
  }

  void _drawWood(Canvas canvas, double x, double y) {
    final paint = Paint()..color = const Color(0xFF9B5B2C);

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(-0.3);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-19, -6, 38, 12),
        const Radius.circular(5),
      ),
      paint,
    );

    canvas.drawCircle(
      const Offset(-17, 0),
      6,
      Paint()..color = const Color(0xFFD49A5B),
    );

    canvas.restore();
  }

  void _drawRock(Canvas canvas, double x, double y) {
    canvas.drawOval(
      Rect.fromLTWH(x - 15, y - 10, 30, 20),
      Paint()..color = const Color(0xFF929A91),
    );

    canvas.drawOval(
      Rect.fromLTWH(x - 8, y - 9, 12, 7),
      Paint()..color = const Color(0xFFBEC5B8),
    );
  }
}
