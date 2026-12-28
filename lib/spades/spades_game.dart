import '../games/saved_game.dart';
import 'spades_hand.dart';
import 'spades_rules.dart';

/// A game of Spades. Players 0 and 1 form the first team, 2 and 3 the second.
class SpadesGame extends SavedGame {
  static const playerCount = 4;

  /// Finished hands only, so all of them count toward the score.
  final List<SpadesHand> hands;

  /// The hand that is being entered. It does not count until it is finished.
  final SpadesHand openHand;

  SpadesGame({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required super.players,
    List<SpadesHand> hands = const [],
    this.openHand = const SpadesHand(),
  }) : hands = List.unmodifiable(hands);

  factory SpadesGame.start({
    required String id,
    required DateTime now,
    required List<String> players,
  }) => SpadesGame(
    id: id,
    createdAt: now,
    updatedAt: now,
    players: checkedPlayers(players, min: playerCount, max: playerCount),
  );

  /// The two players of team 0 or 1.
  List<String> teamPlayers(int team) => players.sublist(team * 2, team * 2 + 2);

  List<(TeamResult, TeamResult)> get results => scoreGame(hands);

  /// The winning team (0 or 1), or null while the game goes on.
  int? get winner => gameWinner(hands);

  @override
  bool get isFinished => winner != null;

  SpadesGame withOpenHand(SpadesHand hand) => _copy(openHand: hand);

  /// Moves the open hand to the finished hands and starts an empty one.
  /// Throws a [StateError] when the hand is incomplete or the game is won.
  SpadesGame finishOpenHand() {
    if (!openHand.isComplete) throw StateError('The hand is not complete');
    if (isFinished) throw StateError('The game is already won');
    return _copy(hands: [...hands, openHand], openHand: const SpadesHand());
  }

  /// Replaces a finished hand. Throws a [StateError] when it is incomplete.
  SpadesGame withCorrectedHand(int index, SpadesHand hand) {
    if (!hand.isComplete) throw StateError('The hand is not complete');
    return _copy(hands: [...hands]..[index] = hand);
  }

  SpadesGame withoutHand(int index) =>
      _copy(hands: [...hands]..removeAt(index));

  @override
  SpadesGame withUpdatedAt(DateTime time) => _copy(updatedAt: time);

  SpadesGame _copy({
    DateTime? updatedAt,
    List<SpadesHand>? hands,
    SpadesHand? openHand,
  }) => SpadesGame(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    players: players,
    hands: hands ?? this.hands,
    openHand: openHand ?? this.openHand,
  );

  @override
  Map<String, Object?> toJson() => {
    ...baseJson(),
    'hands': [for (final hand in hands) _handToJson(hand)],
    'openHand': _handToJson(openHand),
  };

  /// Throws when the data is damaged or breaks the rules of a saved game.
  factory SpadesGame.fromJson(Map<String, Object?> json) {
    final hands = [
      for (final hand in json['hands'] as List) _handFromJson(hand),
    ];
    if (hands.any((hand) => !hand.isComplete)) {
      throw const FormatException('A finished hand is not complete');
    }
    return SpadesGame(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      players: checkedPlayers(
        (json['players'] as List).cast<String>(),
        min: playerCount,
        max: playerCount,
      ),
      hands: hands,
      openHand: _handFromJson(json['openHand']),
    );
  }
}

List<Object?> _handToJson(SpadesHand hand) => [
  for (final team in hand.teams)
    {
      'bids': [
        for (final bid in team.bids)
          {'tricks': bid.tricks, 'nil': bid.nilResult?.name},
      ],
      'won': team.tricksWon,
    },
];

SpadesHand _handFromJson(Object? json) {
  final [first, second] = json as List;
  return SpadesHand(
    firstTeam: _teamFromJson(first as Map),
    secondTeam: _teamFromJson(second as Map),
  );
}

TeamHand _teamFromJson(Map json) {
  final [first, second] = json['bids'] as List;
  return TeamHand(
    firstBid: _bidFromJson(first as Map),
    secondBid: _bidFromJson(second as Map),
    tricksWon: _tricksFromJson(json['won']),
  );
}

PlayerBid _bidFromJson(Map json) {
  final nil = json['nil'] as String?;
  return switch (_tricksFromJson(json['tricks'])) {
    null => const PlayerBid.none(),
    0 => PlayerBid.nil(nil == null ? null : NilResult.values.byName(nil)),
    final tricks => PlayerBid(tricks),
  };
}

int? _tricksFromJson(Object? json) {
  final tricks = json as int?;
  if (tricks != null && (tricks < 0 || tricks > tricksPerHand)) {
    throw FormatException('Not a number of tricks', tricks);
  }
  return tricks;
}
