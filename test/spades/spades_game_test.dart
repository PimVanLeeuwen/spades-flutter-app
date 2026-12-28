import 'package:flutter_test/flutter_test.dart';
import 'package:spades/spades/spades_game.dart';
import 'package:spades/spades/spades_hand.dart';

const _nine = TeamHand(
  firstBid: PlayerBid(5),
  secondBid: PlayerBid(4),
  tricksWon: 9,
);
const _four = TeamHand(
  firstBid: PlayerBid(3),
  secondBid: PlayerBid(1),
  tricksWon: 4,
);
const _hand = SpadesHand(firstTeam: _nine, secondTeam: _four);

SpadesGame newGame() => SpadesGame.start(
  id: 'a',
  now: DateTime.utc(2027),
  players: ['Anna', ' Bram ', 'Cas', 'Dewi'],
);

SpadesGame play(SpadesGame game, int hands) {
  for (var i = 0; i < hands; i++) {
    game = game.withOpenHand(_hand).finishOpenHand();
  }
  return game;
}

void main() {
  test('starts with trimmed names, two teams and no score', () {
    final game = newGame();
    expect(game.teamPlayers(0), ['Anna', 'Bram']);
    expect(game.teamPlayers(1), ['Cas', 'Dewi']);
    expect(game.results, isEmpty);
    expect(game.isFinished, isFalse);
  });

  test('needs four players with a name', () {
    SpadesGame start(List<String> players) =>
        SpadesGame.start(id: 'a', now: DateTime.utc(2027), players: players);
    expect(() => start(['A', 'B', 'C']), throwsArgumentError);
    expect(() => start(['A', 'B', 'C', '  ']), throwsArgumentError);
  });

  test('the open hand counts only after it is finished', () {
    final open = newGame().withOpenHand(_hand);
    expect(open.results, isEmpty);
    final finished = open.finishOpenHand();
    expect(finished.results.single.$1.score, 90);
    expect(finished.openHand, const SpadesHand());
  });

  test('an incomplete hand cannot be finished', () {
    expect(() => newGame().finishOpenHand(), throwsStateError);
  });

  test('a won game takes no new hands, but can be corrected', () {
    final won = play(newGame(), 6);
    expect(won.winner, 0);
    expect(() => won.withOpenHand(_hand).finishOpenHand(), throwsStateError);

    final corrected = won.withCorrectedHand(
      0,
      const SpadesHand(firstTeam: _four, secondTeam: _nine),
    );
    expect(corrected.isFinished, isFalse);
    expect(corrected.finishOpenHand, throwsStateError);
    expect(play(corrected, 1).winner, 0);
    expect(won.withoutHand(5).isFinished, isFalse);
    expect(
      () => won.withCorrectedHand(0, const SpadesHand()),
      throwsStateError,
    );
  });
}
