import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'game_controller.dart';
import 'screens/home_screen.dart';
import 'services/game_service.dart';
import 'services/location_service.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Demo mode: simulated seekers, no backend needed.
  // Swap DemoGameService for FirebaseGameService once Firebase is
  // configured (see README).
  runApp(const HideAndSeekApp());
}

class HideAndSeekApp extends StatelessWidget {
  const HideAndSeekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(DemoGameService(), LocationService()),
      child: MaterialApp(
        title: 'Hide & Seek',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
