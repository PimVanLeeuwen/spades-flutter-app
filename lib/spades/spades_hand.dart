import 'package:flutter/foundation.dart';

/// Number of tricks in every hand of Spades.
const int tricksPerHand = 13;

/// How a nil bid ended.
enum NilResult { made, failed }

/// What one player bid. [tricks] is null until a bid is entered, so
/// "not entered yet" is never confused with a nil bid (0 tricks).
@immutable
class PlayerBid {
  final int? tricks;

  /// Only set for a nil bid, once the hand is played.
  final NilResult? nilResult;

  const PlayerBid.none() : tricks = null, nilResult = null;

  const PlayerBid(int this.tricks)
    : assert(tricks >= 0 && tricks <= tricksPerHand),
      nilResult = null;

  const PlayerBid.nil([this.nilResult]) : tricks = 0;

  bool get isEntered => tricks != null;
  bool get isNil => tricks == 0;

  @override
  bool operator ==(Object other) =>
      other is PlayerBid &&
      other.tricks == tricks &&
      other.nilResult == nilResult;

  @override
  int get hashCode => Object.hash(tricks, nilResult);
}

/// One team's side of a hand: two bids and the tricks they won together.
@immutable
class TeamHand {
  final PlayerBid firstBid;
  final PlayerBid secondBid;

  /// Null until entered.
  final int? tricksWon;

  const TeamHand({
    this.firstBid = const PlayerBid.none(),
    this.secondBid = const PlayerBid.none(),
    this.tricksWon,
  }) : assert(
         tricksWon == null || (tricksWon >= 0 && tricksWon <= tricksPerHand),
       );

  List<PlayerBid> get bids => [firstBid, secondBid];

  /// The team bid. Bids that are not entered yet count as 0.
  int get totalBid => (firstBid.tricks ?? 0) + (secondBid.tricks ?? 0);

  int nilCount(NilResult result) =>
      bids.where((bid) => bid.isNil && bid.nilResult == result).length;

  TeamHand withBid(int player, PlayerBid bid) {
    RangeError.checkValueInInterval(player, 0, 1, 'player');
    return TeamHand(
      firstBid: player == 0 ? bid : firstBid,
      secondBid: player == 1 ? bid : secondBid,
      tricksWon: tricksWon,
    );
  }

  TeamHand withTricksWon(int? tricks) =>
      TeamHand(firstBid: firstBid, secondBid: secondBid, tricksWon: tricks);

  @override
  bool operator ==(Object other) =>
      other is TeamHand &&
      other.firstBid == firstBid &&
      other.secondBid == secondBid &&
      other.tricksWon == tricksWon;

  @override
  int get hashCode => Object.hash(firstBid, secondBid, tricksWon);
}

/// Reasons why a hand cannot be finished yet.
enum HandProblem {
  /// A player has no bid.
  bidMissing,

  /// The tricks won are not entered.
  tricksMissing,

  /// The two teams together do not have 13 tricks.
  tricksDoNotAddUp,

  /// A nil bid is not marked as made or failed.
  nilUndecided,

  /// The nil results cannot be true with the tricks this team won.
  nilContradictsTricks,
}

/// One hand of Spades for both teams. Team and player numbers are 0 or 1.
@immutable
class SpadesHand {
  final TeamHand firstTeam;
  final TeamHand secondTeam;

  const SpadesHand({
    this.firstTeam = const TeamHand(),
    this.secondTeam = const TeamHand(),
  });

  List<TeamHand> get teams => [firstTeam, secondTeam];

  /// Sets one bid. A nil result that was chosen before is dropped with the
  /// old bid.
  SpadesHand withBid({
    required int team,
    required int player,
    required PlayerBid bid,
  }) => _withTeam(team, _team(team).withBid(player, bid));

  /// Sets the tricks of one team and gives the rest to the other team.
  SpadesHand withTricksWon({required int team, required int tricks}) {
    RangeError.checkValueInInterval(tricks, 0, tricksPerHand, 'tricks');
    final other = 1 - team;
    return _withTeam(
      team,
      _team(team).withTricksWon(tricks),
    )._withTeam(other, _team(other).withTricksWon(tricksPerHand - tricks));
  }

  /// Everything that still has to be solved before the hand can be finished.
  Set<HandProblem> get problems {
    final found = <HandProblem>{};
    for (final team in teams) {
      if (team.bids.any((bid) => !bid.isEntered)) {
        found.add(HandProblem.bidMissing);
      }
      if (team.bids.any((bid) => bid.isNil && bid.nilResult == null)) {
        found.add(HandProblem.nilUndecided);
      }
      final tricks = team.tricksWon;
      if (tricks == null) {
        found.add(HandProblem.tricksMissing);
      } else if (_nilContradicts(team, tricks)) {
        found.add(HandProblem.nilContradictsTricks);
      }
    }
    final first = firstTeam.tricksWon;
    final second = secondTeam.tricksWon;
    if (first != null && second != null && first + second != tricksPerHand) {
      found.add(HandProblem.tricksDoNotAddUp);
    }
    return found;
  }

  bool get isComplete => problems.isEmpty;

  /// A failed nil took at least one trick, and two made nils took none.
  static bool _nilContradicts(TeamHand team, int tricks) =>
      team.nilCount(NilResult.failed) > tricks ||
      (team.nilCount(NilResult.made) == 2 && tricks > 0);

  TeamHand _team(int team) {
    RangeError.checkValueInInterval(team, 0, 1, 'team');
    return team == 0 ? firstTeam : secondTeam;
  }

  SpadesHand _withTeam(int team, TeamHand value) => SpadesHand(
    firstTeam: team == 0 ? value : firstTeam,
    secondTeam: team == 1 ? value : secondTeam,
  );

  @override
  bool operator ==(Object other) =>
      other is SpadesHand &&
      other.firstTeam == firstTeam &&
      other.secondTeam == secondTeam;

  @override
  int get hashCode => Object.hash(firstTeam, secondTeam);
}
