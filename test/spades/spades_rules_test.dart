import 'package:flutter_test/flutter_test.dart';
import 'package:spades/spades/spades_hand.dart';
import 'package:spades/spades/spades_rules.dart';

const made = PlayerBid.nil(NilResult.made);
const failed = PlayerBid.nil(NilResult.failed);

TeamHand team(PlayerBid first, PlayerBid second, int tricks) =>
    TeamHand(firstBid: first, secondBid: second, tricksWon: tricks);

/// A hand where each team bids [bids] in total and the first team wins
/// [tricks] of the 13 tricks.
SpadesHand hand((int, int) bids, int tricks) {
  TeamHand side(int bid, int won) =>
      team(PlayerBid(bid - 1), const PlayerBid(1), won);
  return SpadesHand(
    firstTeam: side(bids.$1, tricks),
    secondTeam: side(bids.$2, tricksPerHand - tricks),
  );
}

void main() {
  group('one team in one hand', () {
    test('exactly making the bid scores 10 per trick', () {
      final result = scoreTeamHand(
        team(const PlayerBid(2), const PlayerBid(3), 5),
      );
      expect(result.handTotal, 50);
      expect(result.bags, 0);
    });

    test('each overtrick is a bag worth 1 point', () {
      final result = scoreTeamHand(
        team(const PlayerBid(2), const PlayerBid(2), 6),
        scoreBefore: 100,
        openBagsBefore: 3,
      );
      expect(result.bidPoints, 40);
      expect(result.bags, 2);
      expect(result.handTotal, 42);
      expect(result.score, 142);
      expect(result.openBags, 5);
    });

    test('missing the bid costs 10 per trick bid and gives no bags', () {
      final result = scoreTeamHand(
        team(const PlayerBid(3), const PlayerBid(3), 5),
        openBagsBefore: 4,
      );
      expect(result.handTotal, -60);
      expect(result.openBags, 4);
    });

    test('nil scores 100 on top of the partner bid, or costs 100', () {
      expect(scoreTeamHand(team(made, const PlayerBid(4), 4)).handTotal, 140);
      expect(scoreTeamHand(team(const PlayerBid(4), failed, 4)).handTotal, -60);
      expect(scoreTeamHand(team(made, failed, 1)).nilPoints, 0);
      expect(scoreTeamHand(team(made, made, 0)).handTotal, 200);
    });

    test('tricks of a failed nil count toward the team bid', () {
      final result = scoreTeamHand(team(const PlayerBid(4), failed, 5));
      expect(result.bidPoints, 40);
      expect(result.bags, 1);
      expect(result.handTotal, -59);
    });

    test('the tenth bag costs 100 and starts the count again', () {
      final nine = scoreTeamHand(
        team(const PlayerBid(1), const PlayerBid(1), 3),
        openBagsBefore: 8,
      );
      expect(nine.bagPenalty, 0);
      expect(nine.openBags, 9);

      final ten = scoreTeamHand(
        team(const PlayerBid(1), const PlayerBid(1), 4),
        openBagsBefore: 8,
      );
      expect(ten.bagPenalty, -100);
      expect(ten.handTotal, 20 + 2 - 100);
      expect(ten.openBags, 0);
    });

    test('one hand can complete two sets of 10 bags', () {
      final result = scoreTeamHand(team(failed, failed, 13), openBagsBefore: 7);
      expect(result.bagPenalty, -200);
      expect(result.openBags, 0);
    });

    test('a hand without tricks entered is refused', () {
      expect(() => scoreTeamHand(const TeamHand()), throwsArgumentError);
    });
  });

  group('whole game', () {
    test('scores and bags carry over from hand to hand', () {
      final results = scoreGame([hand((5, 6), 7), hand((8, 4), 8)]);
      expect(results, hasLength(2));
      expect(results[0].$1.score, 52);
      expect(results[0].$2.score, 60);
      expect(results[1].$1.score, 132);
      expect(results[1].$1.openBags, 2);
      expect(results[1].$2.score, 101);
      expect(results[1].$2.openBags, 1);
    });

    test('an incomplete hand is refused', () {
      expect(() => scoreGame([const SpadesHand()]), throwsArgumentError);
      expect(
        () =>
            gameWinner([const SpadesHand().withTricksWon(team: 0, tricks: 7)]),
        throwsArgumentError,
      );
    });

    test('a game without hands has no scores and no winner', () {
      expect(scoreGame(const []), isEmpty);
      expect(gameWinner(const []), isNull);
    });
  });

  group('winning', () {
    test('needs 500 points while ahead', () {
      expect(winningTeam(499, 300), isNull);
      expect(winningTeam(500, 300), 0);
      expect(winningTeam(300, 500), 1);
      expect(winningTeam(510, 530), 1);
    });

    test('a tie plays on, also above 500', () {
      expect(winningTeam(0, 0), isNull);
      expect(winningTeam(520, 520), isNull);
    });

    test('a lead of 500 also wins', () {
      expect(winningTeam(300, -200), 0);
      expect(winningTeam(300, -199), isNull);
      expect(winningTeam(-450, 50), 1);
    });

    test('bags decide between teams that are otherwise equal', () {
      // Both teams make a bid of 6 nine times; the first also takes 9 bags.
      final hands = [for (var i = 0; i < 9; i++) hand((6, 6), 7)];
      expect(scoreGame(hands).last.$1.score, 549);
      expect(scoreGame(hands).last.$2.score, 540);
      expect(gameWinner(hands), 0);
    });

    test('correcting an earlier hand changes the winner', () {
      final hands = [for (var i = 0; i < 6; i++) hand((9, 4), 9)];
      expect(gameWinner(hands), 0);
      expect(gameWinner([hand((9, 4), 8), ...hands.skip(1)]), isNull);
    });
  });
}
