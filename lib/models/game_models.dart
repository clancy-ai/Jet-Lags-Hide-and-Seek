/// Core game models. Kept backend-agnostic: the demo service and the
/// Firebase service both speak in these types.
library;

enum PlayerRole { hider, seeker }

enum GamePhase { lobby, hiding, seeking, finished }

class LatLngPoint {
  const LatLngPoint(this.lat, this.lng);
  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
  factory LatLngPoint.fromJson(Map<String, dynamic> json) =>
      LatLngPoint((json['lat'] as num).toDouble(),
          (json['lng'] as num).toDouble());
}

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.role,
    this.location,
    this.ready = false,
    this.online = true,
  });

  final String id;
  final String name;
  final PlayerRole role;

  /// Live location. Seekers' locations are visible to the hider and to
  /// fellow seekers. The hider's location is NEVER sent to seekers:
  /// the backend must strip it (see FirebaseGameService notes).
  final LatLngPoint? location;
  final bool ready;
  final bool online;

  Player copyWith({LatLngPoint? location, bool? ready, bool? online}) =>
      Player(
        id: id,
        name: name,
        role: role,
        location: location ?? this.location,
        ready: ready ?? this.ready,
        online: online ?? this.online,
      );
}

/// A photo question seekers can ask. Asking is unlimited; [points] is
/// what the hider earns for answering, which funds their curses. The
/// cost is the deterrent, not a budget.
class PhotoQuestion {
  const PhotoQuestion({
    required this.id,
    required this.title,
    required this.prompt,
    required this.points,
  });

  final String id;
  final String title;
  final String prompt;
  final int points;
}

abstract final class QuestionCatalog {
  static const List<PhotoQuestion> photo = [
    PhotoQuestion(
      id: 'nearest_station',
      title: 'Nearest train station',
      prompt: 'Photo of the nearest station sign.',
      points: 100,
    ),
    PhotoQuestion(
      id: 'selfie',
      title: 'Selfie',
      prompt: "Hider's selfie, right now.",
      points: 150,
    ),
    PhotoQuestion(
      id: 'upward',
      title: 'Upward photo',
      prompt: 'Straight up at the sky.',
      points: 75,
    ),
    PhotoQuestion(
      id: 'nearest_tree',
      title: 'Nearest tree',
      prompt: 'Photo of the closest tree.',
      points: 50,
    ),
    PhotoQuestion(
      id: 'nearest_shop',
      title: 'Nearest shop front',
      prompt: 'Photo of the nearest shop sign.',
      points: 100,
    ),
    PhotoQuestion(
      id: 'street',
      title: "Street you're on",
      prompt: 'Photo of the road surface.',
      points: 75,
    ),
  ];
}

enum QuestionStatus { pending, answered, expired }

class QuestionRequest {
  const QuestionRequest({
    required this.id,
    required this.question,
    required this.askedBy,
    required this.askedAt,
    this.status = QuestionStatus.pending,
    this.photoUrl,
  });

  final String id;
  final PhotoQuestion question;
  final String askedBy;
  final DateTime askedAt;
  final QuestionStatus status;

  /// In-app photo answer (Storage URL in Firebase mode, local path in demo).
  final String? photoUrl;

  /// Hider must answer within this window.
  static const answerWindow = Duration(minutes: 10);

  DateTime get deadline => askedAt.add(answerWindow);
}

/// A curse the hider can roll. 1 die = mild pool, 2 dice = intense pool;
/// the roll total picks within the pool (higher roll, worse curse).
class Curse {
  const Curse({
    required this.id,
    required this.title,
    required this.description,
    required this.dice,
    required this.minRoll,
    required this.duration,
  });

  final String id;
  final String title;
  final String description;

  /// 1 or 2 dice.
  final int dice;

  /// Minimum roll total for this curse to be selected.
  final int minRoll;
  final Duration duration;
}

abstract final class CurseCatalog {
  static const int oneDieCost = 100;
  static const int twoDiceCost = 250;

  static const List<Curse> all = [
    // 1 die, mild.
    Curse(
      id: 'freeze_5',
      title: 'The Freeze',
      description: 'The whole seeker team must stop moving.',
      dice: 1,
      minRoll: 1,
      duration: Duration(minutes: 5),
    ),
    Curse(
      id: 'silence',
      title: 'Silence',
      description: 'Seekers may not speak to each other. Text only.',
      dice: 1,
      minRoll: 3,
      duration: Duration(minutes: 10),
    ),
    Curse(
      id: 'detour',
      title: 'Detour',
      description: 'Seekers must walk to the nearest park and back '
          'before continuing the hunt.',
      dice: 1,
      minRoll: 5,
      duration: Duration(minutes: 15),
    ),
    // 2 dice, intense.
    Curse(
      id: 'freeze_10',
      title: 'Deep Freeze',
      description: 'The whole seeker team must stop moving. '
          'No questions during a curse.',
      dice: 2,
      minRoll: 2,
      duration: Duration(minutes: 10),
    ),
    Curse(
      id: 'phone_lock',
      title: 'Phone Lock',
      description: 'Seekers lock their phones in a bag. '
          'Navigate from memory.',
      dice: 2,
      minRoll: 7,
      duration: Duration(minutes: 15),
    ),
    Curse(
      id: 'blindfold_walk',
      title: 'Blindfold Walk',
      description: 'One seeker is blindfolded and guided by the team '
          'for the duration.',
      dice: 2,
      minRoll: 10,
      duration: Duration(minutes: 10),
    ),
  ];

  /// Highest curse in the [dice] pool whose minRoll the roll meets.
  static Curse forRoll(int dice, int rollTotal) {
    final pool = all.where((c) => c.dice == dice).toList()
      ..sort((a, b) => a.minRoll.compareTo(b.minRoll));
    var chosen = pool.first;
    for (final curse in pool) {
      if (rollTotal >= curse.minRoll) chosen = curse;
    }
    return chosen;
  }
}

class ActiveCurse {
  const ActiveCurse({
    required this.curse,
    required this.rollTotal,
    required this.startedAt,
  });

  final Curse curse;
  final int rollTotal;
  final DateTime startedAt;

  DateTime get endsAt => startedAt.add(curse.duration);
  bool get isActive => DateTime.now().isBefore(endsAt);
  Duration get remaining => endsAt.difference(DateTime.now());
}

/// One game: a single hider plus a synced seeker team. Each hider is
/// separate — another hider means another game/session.
class GameSession {
  const GameSession({
    required this.code,
    required this.phase,
    required this.players,
    required this.hiderPoints,
    this.questions = const [],
    this.activeCurse,
  });

  final String code;
  final GamePhase phase;
  final List<Player> players;

  /// Points the hider has earned from answered questions, minus dice
  /// rolls. Seekers have no balance: questions are unlimited.
  final int hiderPoints;

  final List<QuestionRequest> questions;
  final ActiveCurse? activeCurse;

  Player get hider => players.firstWhere((p) => p.role == PlayerRole.hider);
  List<Player> get seekers =>
      players.where((p) => p.role == PlayerRole.seeker).toList();

  QuestionRequest? get pendingQuestion {
    for (final q in questions.reversed) {
      if (q.status == QuestionStatus.pending) return q;
    }
    return null;
  }
}
