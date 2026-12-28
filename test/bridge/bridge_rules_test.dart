import 'package:flutter_test/flutter_test.dart';
import 'package:spades/bridge/bridge_rules.dart';

void main() {
  test('normal scores get no warning', () {
    for (final score in [10, 12, 36, -2, -26]) {
      expect(scoreWarning(score, players: 4), isNull, reason: '$score');
    }
  });

  test('0 to +8 is unlikely', () {
    for (final score in [0, 2, 4, 6, 8]) {
      expect(scoreWarning(score, players: 4), ScoreWarning.unlikely);
    }
  });

  test('odd scores are pointed out', () {
    for (final score in [-3, 5, 13]) {
      expect(scoreWarning(score, players: 4), ScoreWarning.odd);
    }
  });

  test('the reach depends on the number of players', () {
    expect(scoreWarning(38, players: 4), ScoreWarning.outOfReach);
    expect(scoreWarning(-28, players: 4), ScoreWarning.outOfReach);
    expect(scoreWarning(38, players: 3), isNull);
    expect((highestScore(2), lowestScore(2)), (62, -52));
    expect((highestScore(3), lowestScore(3)), (44, -34));
    expect((highestScore(10), lowestScore(10)), (20, -10));
  });
}
