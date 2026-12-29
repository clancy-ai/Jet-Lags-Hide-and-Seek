import 'dart:async';

import 'package:flutter/foundation.dart';

import 'models/game_models.dart';
import 'services/game_service.dart';
import 'services/location_service.dart';

/// App state: who I am, which game, and the live session snapshot.
class GameController extends ChangeNotifier {
  GameController(this._service, this._location);

  final GameService _service;
  final LocationService _location;

  String myName = 'Sriram';
  PlayerRole myRole = PlayerRole.hider;
  String get myId => 'me';

  GameSession? session;
  StreamSubscription<GameSession>? _sessionSub;
  StreamSubscription<LatLngPoint>? _locationSub;

  bool get isHider => myRole == PlayerRole.hider;
  bool get inGame => session != null;

  Future<void> createGame() async {
    myRole = PlayerRole.hider;
    final created = await _service.createGame(hostName: myName);
    session = created;
    _attach(created.code);
  }

  Future<void> joinGame(String code, PlayerRole role) async {
    myRole = role;
    final joined =
        await _service.joinGame(code: code, name: myName, role: role);
    session = joined;
    _attach(joined.code);
  }

  void _attach(String code) {
    _sessionSub?.cancel();
    _sessionSub = _service.watchSession(code).listen((snapshot) {
      session = snapshot;
      notifyListeners();
    });
    _startPublishingLocation(code);
  }

  /// Seekers publish live location (hider + teammates see it).
  /// The hider never publishes: seekers must not see them.
  Future<void> _startPublishingLocation(String code) async {
    if (isHider) return;
    if (!await _location.ensurePermission()) return;
    _locationSub?.cancel();
    _locationSub = _location.watch().listen(
          (point) => _service.publishLocation(code, myId, point),
        );
  }

  Future<void> startGame() => _service.startGame(session!.code);

  Future<void> askQuestion(PhotoQuestion question) =>
      _service.askQuestion(session!.code, myId, question);

  Future<void> answerQuestion(String requestId, String photoPath) =>
      _service.answerQuestion(session!.code, requestId, photoPath);

  Future<ActiveCurse> rollCurse(int dice) =>
      _service.rollCurse(session!.code, dice);

  @override
  void dispose() {
    _sessionSub?.cancel();
    _locationSub?.cancel();
    _service.dispose();
    super.dispose();
  }
}
