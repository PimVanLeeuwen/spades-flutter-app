const int _cards = 52;
const int _pointsForCorrectBid = 10;
const int _pointsPerTrick = 2;

/// Why a round score looks like a mistake. House rules differ, so this is
/// only ever a hint and never stops anyone.
enum ScoreWarning {
  /// All scores go in steps of 2 and 10.
  odd,

  /// 0 to +8: a correct bid gives at least 10, a wrong one costs points.
  unlikely,

  /// More than winning, or less than missing, every trick could give.
  outOfReach,
}

/// The most tricks in one round, when all cards are dealt.
int mostTricks(int players) => _cards ~/ players;

int highestScore(int players) =>
    _pointsForCorrectBid + _pointsPerTrick * mostTricks(players);

int lowestScore(int players) => -_pointsPerTrick * mostTricks(players);

/// What is odd about one player's [score] of one round, or null.
ScoreWarning? scoreWarning(int score, {required int players}) {
  if (score > highestScore(players) || score < lowestScore(players)) {
    return ScoreWarning.outOfReach;
  }
  if (score.isOdd) return ScoreWarning.odd;
  if (score >= 0 && score < _pointsForCorrectBid) return ScoreWarning.unlikely;
  return null;
}
