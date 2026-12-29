import '../models/game_models.dart';
import 'game_service.dart';

/// Real multi-device sync on Firebase. Not wired yet — the app runs on
/// [DemoGameService] until the Firebase project exists (README has the
/// setup steps). The data layout below is the contract to implement.
///
/// Firestore layout:
///   games/{code}
///     phase, hiderPoints, createdAt
///     players/{playerId}        name, role, ready, online
///     locations/{playerId}      lat, lng, updatedAt   (seekers only)
///     questions/{requestId}     questionId, askedBy, askedAt,
///                               status, photoUrl
///     curses/current            curseId, rollTotal, startedAt
///   Storage: games/{code}/answers/{requestId}.jpg
///
/// Privacy rule that matters: the hider's location is never written to
/// Firestore at all. Seekers publish theirs; the hider only reads.
/// That makes "seekers cannot see the hider" a property of the data,
/// not of the UI. Security rules should also block seekers from
/// reading anything hider-only if that ever changes.
///
/// Points and curse rolls must be transactions (read hiderPoints,
/// check, deduct, write curse) so two rolls can't double-spend.
class FirebaseGameService implements GameService {
  Never _todo() => throw UnimplementedError(
        'Firebase not configured yet — see README "Firebase setup". '
        'The app currently runs on DemoGameService.',
      );

  @override
  Stream<GameSession> watchSession(String code) => _todo();

  @override
  Future<GameSession> createGame({required String hostName}) async => _todo();

  @override
  Future<GameSession> joinGame({
    required String code,
    required String name,
    required PlayerRole role,
  }) async =>
      _todo();

  @override
  Future<void> setReady(String code, String playerId, bool ready) async =>
      _todo();

  @override
  Future<void> startGame(String code) async => _todo();

  @override
  Future<void> publishLocation(
          String code, String playerId, LatLngPoint location) async =>
      _todo();

  @override
  Future<void> askQuestion(
          String code, String seekerId, PhotoQuestion question) async =>
      _todo();

  @override
  Future<void> answerQuestion(
          String code, String requestId, String photoPath) async =>
      _todo();

  @override
  Future<ActiveCurse> rollCurse(String code, int dice) async => _todo();

  @override
  void dispose() {}
}
