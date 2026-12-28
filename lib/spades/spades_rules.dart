import 'package:flutter/foundation.dart';

import 'spades_hand.dart';

const int pointsPerBidTrick = 10;
const int nilPoints = 100;
const int bagsPerPenalty = 10;
const int bagPenaltyPoints = 100;

/// A team that is ahead wins with this score.
const int targetScore = 500;

/// A team also wins when it is this many points ahead, whatever its score.
const int winningLead = 500;

/// What one team scored in one hand, and where that leaves the team.
@immutable
class TeamResult {
  /// Plus or minus 10 per trick of the team bid.
  final int bidPoints;

  /// Overtricks in this hand, worth 1 point each.
  final int bags;

  /// Plus or minus 100 per nil bid.
  final int nilPoints;

  /// 0, or -100 when this hand completed a set of 10 bags.
  final int bagPenalty;

  /// Score of the whole game up to and including this hand.
  final int score;

  /// Bags left after this hand, 0 to 9.
  final int openBags;

  const TeamResult({
    required this.bidPoints,
    required this.bags,
    required this.nilPoints,
    required this.bagPenalty,
    required this.score,
    required this.openBags,
  });

  int get handTotal => bidPoints + bags + nilPoints + bagPenalty;
}

/// Scores one team's side of a complete hand, on top of the [scoreBefore] and
/// [openBagsBefore] the team started the hand with.
TeamResult scoreTeamHand(
  TeamHand hand, {
  int scoreBefore = 0,
  int openBagsBefore = 0,
}) {
  final tricks = hand.tricksWon;
  if (tricks == null) {
    throw ArgumentError.value(hand, 'hand', 'has no tricks entered');
  }

  final bid = hand.totalBid;
  final madeBid = tricks >= bid;
  final bidPoints = (madeBid ? bid : -bid) * pointsPerBidTrick;
  final bags = madeBid ? tricks - bid : 0;
  final nils =
      (hand.nilCount(NilResult.made) - hand.nilCount(NilResult.failed)) *
      nilPoints;

  final allBags = openBagsBefore + bags;
  final penalty = -(allBags ~/ bagsPerPenalty) * bagPenaltyPoints;

  return TeamResult(
    bidPoints: bidPoints,
    bags: bags,
    nilPoints: nils,
    bagPenalty: penalty,
    score: scoreBefore + bidPoints + bags + nils + penalty,
    openBags: allBags % bagsPerPenalty,
  );
}

/// Scores a list of finished hands. The result has one entry per hand, each
/// with the result of the first and the second team.
///
/// Throws an [ArgumentError] when a hand is not complete, so a half-entered
/// hand can never count toward a score or a win.
List<(TeamResult, TeamResult)> scoreGame(List<SpadesHand> finishedHands) {
  final results = <(TeamResult, TeamResult)>[];
  for (final (index, hand) in finishedHands.indexed) {
    if (!hand.isComplete) {
      throw ArgumentError.value(
        hand.problems,
        'finishedHands[$index]',
        'is not complete',
      );
    }
    final previous = results.lastOrNull;
    results.add((
      scoreTeamHand(
        hand.firstTeam,
        scoreBefore: previous?.$1.score ?? 0,
        openBagsBefore: previous?.$1.openBags ?? 0,
      ),
      scoreTeamHand(
        hand.secondTeam,
        scoreBefore: previous?.$2.score ?? 0,
        openBagsBefore: previous?.$2.openBags ?? 0,
      ),
    ));
  }
  return results;
}

/// The winning team (0 or 1) at these scores, or null when the game goes on.
///
/// A team wins when it is ahead with [targetScore] or more, or when it leads
/// by [winningLead] or more. A tie always plays on.
int? winningTeam(int firstScore, int secondScore) {
  if (firstScore == secondScore) return null;
  final leader = firstScore > secondScore ? 0 : 1;
  final high = leader == 0 ? firstScore : secondScore;
  final low = leader == 0 ? secondScore : firstScore;
  return high >= targetScore || high - low >= winningLead ? leader : null;
}

/// The winner after the last of the [finishedHands], or null when there is
/// none. Correcting an earlier hand can therefore change the winner.
int? gameWinner(List<SpadesHand> finishedHands) {
  final last = scoreGame(finishedHands).lastOrNull;
  return last == null ? null : winningTeam(last.$1.score, last.$2.score);
}
