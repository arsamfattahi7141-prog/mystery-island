import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/mystery_island_game.dart';
import 'screens/game_screen.dart';
import 'screens/hengam_menu.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HENGAM',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF526B55),
          brightness: Brightness.dark,
        ),
      ),
      home: const HengamHome(),
    );
  }
}

class HengamHome extends StatefulWidget {
  const HengamHome({super.key});

  @override
  State<HengamHome> createState() => _HengamHomeState();
}

class _HengamHomeState extends State<HengamHome> {
  late final MysteryIslandGame _game;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _game = MysteryIslandGame();
  }

  void _startGame() {
    setState(() {
      _started = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_started) {
      return GameScreen(game: _game);
    }

    return HengamMenu(
      onStart: _startGame,
    );
  }
}
