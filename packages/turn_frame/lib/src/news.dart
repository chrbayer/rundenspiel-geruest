/// What a player who is not looking has to be told about one of their games.
/// The same for every game, as the Android part of the app reads it without
/// any knowledge of the rules. Servers answer it to `news`, with null for
/// tickets they do not know.
class GameNews {
  const GameNews({
    required this.phase,
    required this.round,
    required this.needsMe,
    required this.isCreator,
    required this.people,
    required this.freeSeats,
  });

  final NewsPhase phase;

  /// A new number means something new to do.
  final int round;

  /// Whether the others wait for this player.
  final bool needsMe;
  final bool isCreator;

  /// The names of all humans, the creator first.
  final List<String> people;
  final int freeSeats;

  Map<String, dynamic> toJson() => {
    'phase': phase.name,
    'round': round,
    'needsMe': needsMe,
    'creator': isCreator,
    'people': people,
    'free': freeSeats,
  };
}

enum NewsPhase { lobby, running, finished }
