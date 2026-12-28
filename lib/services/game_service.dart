import 'dart:async';
import 'dart:math';

import '../models/game_models.dart';

/// Backend contract. Two implementations:
///  - [DemoGameService]: in-memory, simulated seekers, runs with no setup.
///  - FirebaseGameService (firebase_game_service.dart): real sync.
abstract class GameService {
  /// Live session snapshots (players, points, questions, curse).
  Stream<GameSession> watchSession(String code);

  Future<GameSession> createGame({required String hostName});
  Future<GameSession> joinGame({
    required String code,
    required String name,
    required PlayerRole role,
  });

  Future<void> setReady(String code, String playerId, bool ready);
  Future<void> startGame(String code);

  /// Publish my live location. Seekers publish to everyone; the hider's
  /// location must only ever reach the hider's own device.
  Future<void> publishLocation(
      String code, String playerId, LatLngPoint location);

  /// Seeker asks a photo question. Unlimited; hider earns on answer.
  Future<void> askQuestion(
      String code, String seekerId, PhotoQuestion question);

  /// Hider answers with an in-app photo. Awards the question's points.
  Future<void> answerQuestion(
      String code, String requestId, String photoPath);

  /// Hider spends points rolling 1 or 2 dice; returns the curse applied
  /// to the whole seeker team.
  Future<ActiveCurse> rollCurse(String code, int dice);

  void dispose() {}
}

/// In-memory demo: one hider (you, by default) and three simulated
/// seekers drifting on the map, so every screen works before Firebase
/// and Google Maps keys exist.
class DemoGameService implements GameService {
  final _random = Random();
  final _controller = StreamController<GameSession>.broadcast();
  Timer? _drift;

  GameSession? _session;
  int _questionSeq = 0;

  static const _centre = LatLngPoint(13.0524, 80.2174); // Kodambakkam

  GameSession get _current => _session!;

  void _emit() => _controller.add(_current);

  @override
  Stream<GameSession> watchSession(String code) async* {
    if (_session != null) yield _current;
    yield* _controller.stream;
  }

  @override
  Future<GameSession> createGame({required String hostName}) async {
    _session = GameSession(
      code: 'K7PX-42',
      phase: GamePhase.lobby,
      hiderPoints: 0,
      players: [
        Player(
          id: 'me',
          name: hostName,
          role: PlayerRole.hider,
          location: _centre,
          ready: true,
        ),
        const Player(
          id: 'adi',
          name: 'Adi',
          role: PlayerRole.seeker,
          location: LatLngPoint(13.0580, 80.2100),
          ready: true,
        ),
        const Player(
          id: 'sai',
          name: 'Sai',
          role: PlayerRole.seeker,
          location: LatLngPoint(13.0470, 80.2260),
          ready: true,
        ),
        const Player(
          id: 'aravind',
          name: 'Aravind',
          role: PlayerRole.seeker,
          location: LatLngPoint(13.0410, 80.2050),
        ),
      ],
    );
    _startDrift();
    _emit();
    return _current;
  }

  @override
  Future<GameSession> joinGame({
    required String code,
    required String name,
    required PlayerRole role,
  }) async {
    // Demo: joining just creates the same seeded session, with you in
    // the chosen role.
    final session = await createGame(hostName: name);
    if (role == PlayerRole.seeker) {
      _session = GameSession(
        code: session.code,
        phase: session.phase,
        hiderPoints: session.hiderPoints,
        players: [
          const Player(
            id: 'hider',
            name: 'Hider',
            role: PlayerRole.hider,
            ready: true,
            // No location: seekers never receive it.
          ),
          Player(
            id: 'me',
            name: name,
            role: PlayerRole.seeker,
            location: _centre,
            ready: true,
          ),
          ...session.seekers,
        ],
      );
      _emit();
    }
    return _current;
  }

  void _startDrift() {
    _drift?.cancel();
    _drift = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_session == null) return;
      final players = _current.players.map((p) {
        if (p.role != PlayerRole.seeker || p.location == null) return p;
        final loc = p.location!;
        return p.copyWith(
          location: LatLngPoint(
            loc.lat + (_random.nextDouble() - 0.5) * 0.0012,
            loc.lng + (_random.nextDouble() - 0.5) * 0.0012,
          ),
        );
      }).toList();
      _replace(players: players);
    });
  }

  void _replace({
    GamePhase? phase,
    List<Player>? players,
    int? hiderPoints,
    List<QuestionRequest>? questions,
    ActiveCurse? activeCurse,
    bool clearCurse = false,
  }) {
    _session = GameSession(
      code: _current.code,
      phase: phase ?? _current.phase,
      players: players ?? _current.players,
      hiderPoints: hiderPoints ?? _current.hiderPoints,
      questions: questions ?? _current.questions,
      activeCurse: clearCurse ? null : (activeCurse ?? _current.activeCurse),
    );
    _emit();
  }

  @override
  Future<void> setReady(String code, String playerId, bool ready) async {
    _replace(
      players: _current.players
          .map((p) => p.id == playerId ? p.copyWith(ready: ready) : p)
          .toList(),
    );
  }

  @override
  Future<void> startGame(String code) async {
    _replace(phase: GamePhase.seeking);
  }

  @override
  Future<void> publishLocation(
      String code, String playerId, LatLngPoint location) async {
    _replace(
      players: _current.players
          .map((p) => p.id == playerId ? p.copyWith(location: location) : p)
          .toList(),
    );
  }

  @override
  Future<void> askQuestion(
      String code, String seekerId, PhotoQuestion question) async {
    if (_current.activeCurse?.isActive ?? false) {
      throw StateError('No questions during a curse.');
    }
    final request = QuestionRequest(
      id: 'q${_questionSeq++}',
      question: question,
      askedBy: seekerId,
      askedAt: DateTime.now(),
    );
    _replace(questions: [..._current.questions, request]);
  }

  @override
  Future<void> answerQuestion(
      String code, String requestId, String photoPath) async {
    var earned = 0;
    final questions = _current.questions.map((q) {
      if (q.id != requestId) return q;
      earned = q.question.points;
      return QuestionRequest(
        id: q.id,
        question: q.question,
        askedBy: q.askedBy,
        askedAt: q.askedAt,
        status: QuestionStatus.answered,
        photoUrl: photoPath,
      );
    }).toList();
    _replace(
      questions: questions,
      hiderPoints: _current.hiderPoints + earned,
    );
  }

  @override
  Future<ActiveCurse> rollCurse(String code, int dice) async {
    final cost =
        dice == 1 ? CurseCatalog.oneDieCost : CurseCatalog.twoDiceCost;
    if (_current.hiderPoints < cost) {
      throw StateError('Not enough points: need $cost.');
    }
    var roll = 0;
    for (var i = 0; i < dice; i++) {
      roll += _random.nextInt(6) + 1;
    }
    final active = ActiveCurse(
      curse: CurseCatalog.forRoll(dice, roll),
      rollTotal: roll,
      startedAt: DateTime.now(),
    );
    _replace(
      hiderPoints: _current.hiderPoints - cost,
      activeCurse: active,
    );
    return active;
  }

  @override
  void dispose() {
    _drift?.cancel();
    _controller.close();
  }
}
