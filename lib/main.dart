
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MysteryIslandApp());
}

class MysteryIslandApp extends StatelessWidget {
  const MysteryIslandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mystery Island',
      theme: ThemeData.dark(),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: MysteryIslandGame(),
      ),
    );
  }
}

class MysteryIslandGame extends FlameGame {
  @override
  Color backgroundColor() => const Color(0xFF123D39);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
  }
}
