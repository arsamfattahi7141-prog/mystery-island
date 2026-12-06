
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'game/mystery_island_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MysteryIslandApp());
}

class MysteryIslandApp extends StatelessWidget {
  const MysteryIslandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mystery Island',
      home: GameScreen(),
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
