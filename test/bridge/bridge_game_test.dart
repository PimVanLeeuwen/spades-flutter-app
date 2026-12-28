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

  group('finishing', () {
    BridgeGame played(List<List<int>> rounds) {
      var game = newGame();
      for (final (index, scores) in rounds.indexed) {
        game = game.withNewRound().withCorrectedRound(index, scores);
      }
      return game;
    }

    test('the highest total wins and a tie shares the win', () {
      final game = played([
        [12, 10, -2],
        [-2, 0, 12],
      ]);
      expect(game.winners, isEmpty, reason: 'not finished yet');
      expect(game.withFinished(true).winners, [0, 1, 2]);
      expect(
        game.withCorrectedRound(1, [-4, 0, 12]).withFinished(true).winners,
        [1, 2],
      );
    });

    test('negative totals can win too', () {
      expect(
        played([
          [-6, -2, -4],
        ]).withFinished(true).winners,
        [1],
      );
    });

    test('drops a last round that was never filled in', () {
      final game = played([
        [12, 10, -2],
      ]).withNewRound();
      expect(game.withFinished(true).rounds, hasLength(1));
      expect(game.withFinished(false).rounds, hasLength(2));
    });

    test('needs a score', () {
      expect(newGame().canFinish, isFalse);
      expect(newGame().withNewRound().canFinish, isFalse);
      expect(
        played([
          [0, 0, 2],
        ]).withNewRound().canFinish,
        isTrue,
      );
    });

    test('deleting the only round opens the game again', () {
      final game = played([
        [12, 10, -2],
        [10, 10, 10],
      ]).withFinished(true);
      expect(game.withoutRound(0).isFinished, isTrue);
      expect(game.withoutRound(0).withoutRound(0).isFinished, isFalse);
    });

    test('running totals follow every round', () {
      final game = played([
        [12, 10, -2],
        [-2, 10, 12],
      ]);
      expect(game.runningTotals, [
        [12, 10],
        [10, 20],
        [-2, 10],
      ]);
      expect(newGame().runningTotals, [<int>[], <int>[], <int>[]]);
    });

    test('a corrected round needs a score per player', () {
      final game = newGame().withNewRound();
      expect(() => game.withCorrectedRound(0, [1, 2]), throwsArgumentError);
    });
  });
}
