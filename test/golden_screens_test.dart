// Golden screenshots of every screen, for UI review without a device.
// Regenerate with: flutter test --update-goldens test/golden_screens_test.dart
// PNGs land in test/goldens/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:jet_lags_hide_and_seek/game_controller.dart';
import 'package:jet_lags_hide_and_seek/models/game_models.dart';
import 'package:jet_lags_hide_and_seek/screens/curse_screens.dart';
import 'package:jet_lags_hide_and_seek/screens/home_screen.dart';
import 'package:jet_lags_hide_and_seek/screens/lobby_screen.dart';
import 'package:jet_lags_hide_and_seek/screens/questions_screen.dart';
import 'package:jet_lags_hide_and_seek/services/game_service.dart';
import 'package:jet_lags_hide_and_seek/services/location_service.dart';
import 'package:jet_lags_hide_and_seek/theme.dart';

Future<GameController> _controller(
  WidgetTester tester, {
  required PlayerRole role,
  bool start = true,
}) async {
  final service = DemoGameService();
  final controller = GameController(service, LocationService());
  if (role == PlayerRole.hider) {
    await controller.createGame();
  } else {
    await controller.joinGame('K7PX-42', PlayerRole.seeker);
  }
  if (start) await controller.startGame();
  // Let the session stream deliver.
  await tester.pump(const Duration(milliseconds: 50));
  return controller;
}

Widget _app(GameController controller, Widget home) {
  return ChangeNotifierProvider.value(
    value: controller,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: home,
    ),
  );
}

Future<void> _loadRealFonts() async {
  final fontsDir =
      '${Platform.environment['FLUTTER_ROOT'] ?? '/home/hatch/workspace/flutter'}'
      '/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto')
    ..addFont(File('$fontsDir/Roboto-Regular.ttf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)))
    ..addFont(File('$fontsDir/Roboto-Bold.ttf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)));
  final icons = FontLoader('MaterialIcons')
    ..addFont(File('$fontsDir/MaterialIcons-Regular.otf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)));
  await roboto.load();
  await icons.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadRealFonts);

  Future<void> shoot(
    WidgetTester tester,
    String name,
    GameController controller,
    Widget app,
  ) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await tester.pump();
  }

  testWidgets('01 home', (tester) async {
    final controller = await _controller(tester, role: PlayerRole.hider);
    await shoot(tester, '01-home', controller, _app(controller, const HomeScreen()));
  });

  testWidgets('02 lobby', (tester) async {
    final controller =
        await _controller(tester, role: PlayerRole.hider, start: false);
    await shoot(tester, '02-lobby', controller, _app(controller, const LobbyScreen()));
  });

  testWidgets('05 seeker questions', (tester) async {
    final controller = await _controller(tester, role: PlayerRole.seeker);
    await shoot(tester, '05-seeker-questions', controller, _app(controller, const Scaffold(body: SafeArea(child: QuestionsScreen()))),
    );
  });

  testWidgets('07 hider curses', (tester) async {
    final controller = await _controller(tester, role: PlayerRole.hider);
    await shoot(tester, '07-hider-curses', controller, _app(controller, const Scaffold(body: SafeArea(child: CursesScreen()))),
    );
  });

  testWidgets('08 seeker cursed', (tester) async {
    final controller = await _controller(tester, role: PlayerRole.seeker);
    final active = ActiveCurse(
      curse: CurseCatalog.forRoll(2, 10),
      rollTotal: 10,
      startedAt: DateTime.now(),
    );
    await shoot(tester, '08-seeker-cursed', controller, _app(
        controller,
        Scaffold(body: SafeArea(child: CursedView(active: active))),
      ),
    );
  });
}
