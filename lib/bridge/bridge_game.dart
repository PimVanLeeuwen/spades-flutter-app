import 'dart:math' as math;

import '../games/saved_game.dart';

/// A game of Boeren Bridge: a table of round scores, one column per player.
class BridgeGame extends SavedGame {
  static const minPlayers = 2;
  static const maxPlayers = 10;

  /// Per round the score of every player, in the order of [players].
  final List<List<int>> rounds;

  /// Set by the players; there is no score that ends the game.
  @override
  final bool isFinished;

  BridgeGame({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required super.players,
    List<List<int>> rounds = const [],
    this.isFinished = false,
  }) : rounds = List.unmodifiable([
         for (final round in rounds) List<int>.unmodifiable(round),
       ]);

  factory BridgeGame.start({
    required String id,
    required DateTime now,
    required List<String> players,
  }) => BridgeGame(
    id: id,
    createdAt: now,
    updatedAt: now,
    players: checkedPlayers(players, min: minPlayers, max: maxPlayers),
  );

  /// The sum of all rounds per player.
  List<int> get totals => [
    for (var player = 0; player < players.length; player++)
      rounds.fold(0, (sum, round) => sum + round[player]),
  ];

  /// Per player the total after every round.
  List<List<int>> get runningTotals {
    final totals = List.filled(players.length, 0);
    final perPlayer = [for (final _ in players) <int>[]];
    for (final round in rounds) {
      for (final (player, score) in round.indexed) {
        perPlayer[player].add(totals[player] += score);
      }
    }
    return perPlayer;
  }

  /// The players with the highest total, more than one when they are tied.
  /// Empty until the game is finished.
  List<int> get winners {
    if (!isFinished || rounds.isEmpty) return const [];
    final totals = this.totals;
    final highest = totals.reduce(math.max);
    return [
      for (final (player, total) in totals.indexed)
        if (total == highest) player,
    ];
  }

  /// Whether anyone has a score in the last round. A round of only zeros has
  /// not been filled in yet.
  bool get lastRoundHasScores =>
      rounds.isNotEmpty && rounds.last.any((score) => score != 0);

  /// Whether there is anything to finish with.
  bool get canFinish => rounds.any((round) => round.any((score) => score != 0));

  /// Adds a round in which everyone still has 0.
  BridgeGame withNewRound() =>
      _copy(rounds: [...rounds, List.filled(players.length, 0)]);

  /// Adds [change] (positive or negative) to one score.
  BridgeGame withScoreChange({
    required int round,
    required int player,
    required int change,
  }) {
    final scores = [...rounds[round]];
    scores[player] += change;
    return _copy(rounds: [...rounds]..[round] = scores);
  }

  BridgeGame withCorrectedRound(int round, List<int> scores) {
    if (scores.length != players.length) {
      throw ArgumentError.value(scores, 'scores', 'needs one per player');
    }
    return _copy(rounds: [...rounds]..[round] = scores);
  }

  /// A finished game without any rounds left is open again.
  BridgeGame withoutRound(int round) => _copy(
    rounds: [...rounds]..removeAt(round),
    isFinished: isFinished && rounds.length > 1,
  );

  /// Finishing drops a last round that was added but never filled in.
  BridgeGame withFinished(bool finished) => _copy(
    rounds: finished && rounds.isNotEmpty && !lastRoundHasScores
        ? rounds.sublist(0, rounds.length - 1)
        : rounds,
    isFinished: finished,
  );

  @override
  BridgeGame withUpdatedAt(DateTime time) => _copy(updatedAt: time);

  BridgeGame _copy({
    DateTime? updatedAt,
    List<List<int>>? rounds,
    bool? isFinished,
  }) => BridgeGame(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    players: players,
    rounds: rounds ?? this.rounds,
    isFinished: isFinished ?? this.isFinished,
  );

  @override
  Map<String, Object?> toJson() => {
    ...baseJson(),
    'rounds': rounds,
    'finished': isFinished,
  };

  /// Throws when the data is damaged or breaks the rules of a saved game.
  factory BridgeGame.fromJson(Map<String, Object?> json) {
    final players = checkedPlayers(
      (json['players'] as List).cast<String>(),
      min: minPlayers,
      max: maxPlayers,
    );
    final rounds = [
      for (final round in json['rounds'] as List) List<int>.from(round as List),
    ];
    if (rounds.any((round) => round.length != players.length)) {
      throw const FormatException('A round misses a player');
    }
    return BridgeGame(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      players: players,
      rounds: rounds,
      isFinished: json['finished'] as bool,
    );
  }
}
