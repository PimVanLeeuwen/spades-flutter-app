import 'package:flutter_test/flutter_test.dart';
import 'package:spades/bridge/bridge_game.dart';

BridgeGame newGame([int players = 3]) => BridgeGame.start(
  id: 'b',
  now: DateTime.utc(2027),
  players: [for (var i = 0; i < players; i++) 'Player $i'],
);

void main() {
  test('takes 2 to 10 players', () {
    expect(newGame(2).totals, [0, 0]);
    expect(newGame(10).totals, hasLength(10));
    expect(() => newGame(1), throwsArgumentError);
    expect(() => newGame(11), throwsArgumentError);
  });

  test('rounds add up per player and can be changed later', () {
    var game = newGame().withNewRound().withNewRound();
    game = game.withScoreChange(round: 0, player: 0, change: 10);
    game = game.withScoreChange(round: 0, player: 0, change: 2);
    game = game.withScoreChange(round: 1, player: 0, change: -2);
    game = game.withScoreChange(round: 1, player: 2, change: -10);
    expect(game.rounds, [
      [12, 0, 0],
      [-2, 0, -10],
    ]);
    expect(game.totals, [10, 0, -10]);
    expect(game.withoutRound(0).totals, [-2, 0, -10]);
  });

  test('changing a game leaves the original as it was', () {
    final before = newGame().withNewRound();
    before.withScoreChange(round: 0, player: 1, change: 10);
    expect(before.totals, [0, 0, 0]);
    expect(() => before.rounds[0][0] = 5, throwsUnsupportedError);
  });

  test('is finished only when the players say so', () {
    final game = newGame().withNewRound();
    expect(game.isFinished, isFalse);
    expect(game.withFinished(true).isFinished, isTrue);
    expect(game.withFinished(true).withFinished(false).isFinished, isFalse);
  });
}
