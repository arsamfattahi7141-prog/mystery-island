
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class MysteryIslandGame extends FlameGame {
  @override
  Color backgroundColor() => const Color(0xFF087F8C);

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

    // Ocean waves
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

    // Island shadow
    final shadow = Paint()
      ..color = const Color(0xFF064B50).withValues(alpha: 0.45);

    canvas.drawOval(
      const Rect.fromLTWH(20, 125, 365, 620),
      shadow,
    );

    // Sandy beach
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

    // Green island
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

    // Grass highlights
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

    // Forest trees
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
    final stone = Paint()..color = const Color(0xFFAAA58D);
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

    // Rocks
    final rock = Paint()..color = const Color(0xFF777F78);

    canvas.drawOval(
      const Rect.fromLTWH(65, 475, 27, 19),
      rock,
    );
    canvas.drawOval(
      const Rect.fromLTWH(305, 535, 32, 22),
      rock,
    );
    canvas.drawOval(
      const Rect.fromLTWH(160, 445, 23, 16),
      rock,
    );

    // Player shadow
    canvas.drawOval(
      const Rect.fromLTWH(177, 470, 38, 13),
      Paint()..color = const Color(0xFF183C32),
    );

    // Player body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(183, 450, 27, 35),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF263B59),
    );

    // Player head
    canvas.drawCircle(
      const Offset(196, 444),
      13,
      Paint()..color = const Color(0xFFE9B98A),
    );

    // Player hair
    canvas.drawArc(
      const Rect.fromLTWH(183, 430, 26, 22),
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
}
