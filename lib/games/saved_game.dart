import 'package:flutter/foundation.dart';

/// What every stored game has in common, whichever card game it is.
@immutable
abstract class SavedGame {
  final String id;
  final DateTime createdAt;

  /// When the game last changed. Set by the controller on every save.
  final DateTime updatedAt;

  final List<String> players;

  SavedGame({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required List<String> players,
  }) : players = List.unmodifiable(players);

  bool get isFinished;

  SavedGame withUpdatedAt(DateTime time);

  /// The game as JSON, without the type and version the store adds.
  Map<String, Object?> toJson();

  @protected
  Map<String, Object?> baseJson() => {
    'id': id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'players': players,
  };
}

/// Trims player names and refuses a missing name or a wrong number of players.
List<String> checkedPlayers(
  Iterable<String> names, {
  required int min,
  required int max,
}) {
  final trimmed = [for (final name in names) name.trim()];
  if (trimmed.length < min || trimmed.length > max) {
    throw ArgumentError.value(names, 'names', 'needs $min to $max players');
  }
  if (trimmed.any((name) => name.isEmpty)) {
    throw ArgumentError.value(names, 'names', 'has an empty name');
  }
  return trimmed;
}
