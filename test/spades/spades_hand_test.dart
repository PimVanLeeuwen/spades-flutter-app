import 'package:flutter_test/flutter_test.dart';
import 'package:spades/spades/spades_hand.dart';

const made = PlayerBid.nil(NilResult.made);
const failed = PlayerBid.nil(NilResult.failed);

SpadesHand handWith(PlayerBid first, PlayerBid second, int tricks) =>
    SpadesHand(
      firstTeam: TeamHand(
        firstBid: first,
        secondBid: second,
        tricksWon: tricks,
      ),
      secondTeam: TeamHand(
        firstBid: const PlayerBid(3),
        secondBid: const PlayerBid(3),
        tricksWon: tricksPerHand - tricks,
      ),
    );

void main() {
  test('a new hand misses its bids and tricks', () {
    const hand = SpadesHand();
    expect(hand.problems, {HandProblem.bidMissing, HandProblem.tricksMissing});
    expect(hand.isComplete, isFalse);
  });

  test('a bid that is not entered is not a nil bid', () {
    expect(const PlayerBid.none().isNil, isFalse);
    expect(const PlayerBid.none().isEntered, isFalse);
    expect(const PlayerBid(0).isNil, isTrue);
  });

  test('entering tricks for one team fills in the other', () {
    final first = const SpadesHand().withTricksWon(team: 0, tricks: 8);
    expect(first.firstTeam.tricksWon, 8);
    expect(first.secondTeam.tricksWon, 5);

    final second = first.withTricksWon(team: 1, tricks: 13);
    expect(second.firstTeam.tricksWon, 0);
    expect(second.secondTeam.tricksWon, 13);
  });

  test('entering bids and tricks step by step completes the hand', () {
    var hand = const SpadesHand();
    for (final (team, player, tricks) in [(0, 0, 3), (0, 1, 4), (1, 0, 2)]) {
      hand = hand.withBid(team: team, player: player, bid: PlayerBid(tricks));
      expect(hand.problems, contains(HandProblem.bidMissing));
    }
    hand = hand.withBid(team: 1, player: 1, bid: const PlayerBid(1));
    expect(hand.problems, {HandProblem.tricksMissing});
    hand = hand.withTricksWon(team: 0, tricks: 7);
    expect(hand.isComplete, isTrue);
    expect(hand.firstTeam.totalBid, 7);
    expect(hand.secondTeam.totalBid, 3);
  });

  test('changing a bid keeps the other bid and the tricks', () {
    final hand = handWith(
      const PlayerBid(4),
      made,
      6,
    ).withBid(team: 0, player: 0, bid: const PlayerBid(5));
    expect(hand, handWith(const PlayerBid(5), made, 6));
  });

  test('tricks that do not add up to 13 are a problem', () {
    const team = TeamHand(
      firstBid: PlayerBid(3),
      secondBid: PlayerBid(3),
      tricksWon: 6,
    );
    expect(const SpadesHand(firstTeam: team, secondTeam: team).problems, {
      HandProblem.tricksDoNotAddUp,
    });
  });

  test('a nil bid must be marked as made or failed', () {
    expect(handWith(const PlayerBid.nil(), const PlayerBid(4), 5).problems, {
      HandProblem.nilUndecided,
    });
    expect(handWith(made, const PlayerBid(4), 5).isComplete, isTrue);
    expect(handWith(failed, const PlayerBid(4), 5).isComplete, isTrue);
  });

  test('nil results must be possible with the tricks won', () {
    const contradiction = {HandProblem.nilContradictsTricks};
    expect(handWith(failed, const PlayerBid(4), 0).problems, contradiction);
    expect(handWith(failed, failed, 1).problems, contradiction);
    expect(handWith(made, made, 1).problems, contradiction);

    expect(handWith(failed, failed, 2).isComplete, isTrue);
    expect(handWith(made, failed, 1).isComplete, isTrue);
    expect(handWith(made, made, 0).isComplete, isTrue);
    expect(handWith(made, const PlayerBid(4), 0).isComplete, isTrue);
  });

  test('team, player and trick numbers outside the game are refused', () {
    const hand = SpadesHand();
    expect(() => hand.withTricksWon(team: 0, tricks: 14), throwsRangeError);
    expect(() => hand.withTricksWon(team: 2, tricks: 3), throwsRangeError);
    expect(
      () => hand.withBid(team: 0, player: 2, bid: const PlayerBid(1)),
      throwsRangeError,
    );
  });
}
