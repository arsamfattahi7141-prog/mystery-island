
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

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final MysteryIslandGame game;

  @override
  void initState() {
    super.initState();
    game = MysteryIslandGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GestureDetector(
            onPanUpdate: (details) {
              game.movePlayer(details.delta);
            },
            child: GameWidget(
              game: game,
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _resourceBox(
                    Icons.forest,
                    Colors.orange,
                    game.wood,
                  ),
                  const SizedBox(width: 10),
                  _resourceBox(
                    Icons.landscape,
                    Colors.blueGrey,
                    game.stone,
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 28,
            right: 20,
            child: ElevatedButton.icon(
              onPressed: game.collectNearby,
              icon: const Icon(Icons.backpack),
              label: const Text('جمع‌آوری'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF234D3A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resourceBox(
    IconData icon,
    Color color,
    ValueNotifier<int> value,
  ) {
    return ValueListenableBuilder<int>(
      valueListenable: value,
      builder: (context, amount, child) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: const Color(0xDD172B27),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 7),
              Text(
                '$amount',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
