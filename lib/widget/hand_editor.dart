import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../spades/spades_hand.dart';
import '../spades/spades_rules.dart';
import 'compact_stepper.dart';

/// Turns one version of a hand into the next. Passing the change instead of
/// the result keeps quick taps after each other from overwriting one another.
typedef HandChange = SpadesHand Function(SpadesHand hand);

/// Enters the bids, nil results and tricks of one hand.
class HandEditor extends StatelessWidget {
  static const _labelWidth = 48.0;
  static const _gap = 6.0;

  /// The four players, two per team.
  final List<String> players;
  final SpadesHand hand;

  /// What the hand scores, once it is complete.
  final (TeamResult, TeamResult)? result;
  final ValueChanged<HandChange> onChange;

  const HandEditor({
    super.key,
    required this.players,
    required this.hand,
    required this.result,
    required this.onChange,
  });

  PlayerBid _bid(int player) => hand.teams[player ~/ 2].bids[player % 2];

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    final anyNil = Iterable<int>.generate(4).any((p) => _bid(p).isNil);
    return Column(
      children: [
        _playerRow('', (player) => _PlayerName(players[player], player ~/ 2)),
        _playerRow('Bod', _buildBid),
        if (anyNil)
          _playerRow(
            'Nil',
            (player) =>
                _bid(player).isNil ? _buildNil(player) : const SizedBox(),
          ),
        _teamRow('Slagen', _buildTricks),
        // Always there, so completing the hand does not move the button below.
        _pointsRow('Punten', [_Points(result?.$1), _Points(result?.$2)]),
      ],
    );
  }

  Widget _buildBid(int player) {
    final tricks = _bid(player).tricks;
    void set(PlayerBid Function(int? tricks) next) => onChange(
      (hand) => hand.withBid(
        team: player ~/ 2,
        player: player % 2,
        bid: next(hand.teams[player ~/ 2].bids[player % 2].tricks),
      ),
    );
    return CompactStepper(
      label: 'Bod van ${players[player]}',
      value: switch (tricks) {
        null => '-',
        0 => 'Nil',
        _ => '$tricks',
      },
      onMinus: tricks == 0
          ? null
          : () => set((now) => _bidOf(now == null ? 0 : now - 1)),
      onPlus: tricks == tricksPerHand
          ? null
          : () => set((now) => _bidOf(now == null ? 1 : now + 1)),
    );
  }

  static PlayerBid _bidOf(int tricks) =>
      tricks <= 0 ? const PlayerBid.nil() : PlayerBid(_limit(tricks));

  static int _limit(int tricks) => tricks.clamp(0, tricksPerHand);

  Widget _buildNil(int player) {
    Widget choice(NilResult nil, String label, Color color) => _NilChoice(
      label: label,
      description: '$label: nil van ${players[player]}',
      color: color,
      selected: _bid(player).nilResult == nil,
      onPressed: () => onChange(
        (hand) => hand.teams[player ~/ 2].bids[player % 2].isNil
            ? hand.withBid(
                team: player ~/ 2,
                player: player % 2,
                bid: PlayerBid.nil(nil),
              )
            : hand,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        choice(NilResult.made, 'Gehaald', AppColors.success),
        const SizedBox(height: 4),
        choice(NilResult.failed, 'Mislukt', AppColors.error),
      ],
    );
  }

  Widget _buildTricks(int team) {
    final tricks = hand.teams[team].tricksWon;
    // Most hands end near the bid, so that is where the first tap starts.
    void add(int step) => onChange((hand) {
      final side = hand.teams[team];
      final now = side.tricksWon;
      return hand.withTricksWon(
        team: team,
        tricks: _limit(now == null ? side.totalBid : now + step),
      );
    });
    return CompactStepper(
      label: 'Slagen van ${players[team * 2]} en ${players[team * 2 + 1]}',
      value: tricks == null ? '-' : '$tricks',
      direction: Axis.horizontal,
      onMinus: tricks == 0 ? null : () => add(-1),
      onPlus: tricks == tricksPerHand ? null : () => add(1),
    );
  }

  Widget _playerRow(String label, Widget Function(int player) build) =>
      _row(label, [for (var player = 0; player < 4; player++) build(player)]);

  Widget _teamRow(String label, Widget Function(int team) build) =>
      _row(label, [build(0), build(1)]);

  /// The label is level with the first line of the cells.
  static Widget _pointsRow(String label, List<Widget> cells) =>
      _row(label, cells, align: CrossAxisAlignment.baseline);

  static Widget _row(
    String label,
    List<Widget> cells, {
    CrossAxisAlignment align = CrossAxisAlignment.center,
  }) => Padding(
    padding: const EdgeInsets.only(top: _gap),
    child: Row(
      crossAxisAlignment: align,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(
          width: _labelWidth,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        for (final cell in cells) ...[
          const SizedBox(width: _gap),
          Expanded(child: cell),
        ],
      ],
    ),
  );
}

class _PlayerName extends StatelessWidget {
  final String name;
  final int team;

  const _PlayerName(this.name, this.team);

  @override
  Widget build(BuildContext context) => Text(
    name,
    textAlign: TextAlign.center,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: team == 0 ? AppColors.teamA : AppColors.teamB,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _NilChoice extends StatelessWidget {
  final String label;
  final String description;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  const _NilChoice({
    required this.label,
    required this.description,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(40, 36),
      onPressed: onPressed,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? color : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? color : AppColors.secondary),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            semanticsLabel: description,
            style: TextStyle(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The points of one team in this hand, with what is behind them. Takes the
/// same space without a result.
class _Points extends StatelessWidget {
  final TeamResult? result;

  const _Points(this.result);

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    final notes = [
      if (result != null && result.bags > 0)
        countOf(result.bags, 'overslag', 'overslagen'),
      if (result != null && result.bagPenalty != 0)
        'straf ${result.bagPenalty}',
    ];
    return Column(
      children: [
        Text(
          result == null ? '-' : signed(result.handTotal),
          style: TextStyle(
            color: result == null
                ? AppColors.textMuted
                : pointsColor(result.handTotal),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          notes.join(', '),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

Color pointsColor(int points) =>
    points < 0 ? AppColors.error : AppColors.success;
