import 'package:cupertino_ui/cupertino_ui.dart';

import '../bridge/bridge_game.dart';
import '../bridge/bridge_rules.dart';
import '../colors.dart';
import '../games/game_text.dart';
import 'app_card.dart';

/// One line of the score table: a label, a column per player and an icon.
/// All lines share these widths, so the columns stay below each other.
class _TableRow extends StatelessWidget {
  final String label;
  final List<Widget> cells;
  final Widget? icon;

  const _TableRow({required this.label, required this.cells, this.icon});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: icon == null
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: 22,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      for (final cell in cells)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Center(child: cell),
          ),
        ),
      SizedBox(width: 18, child: icon),
    ],
  );
}

/// Everyone's name and total. The highest total stands out.
class BridgeScoreHeader extends StatelessWidget {
  /// Below this width names stand upright, or only a letter or two would fit.
  static const _narrowColumn = 46.0;

  final BridgeGame game;

  const BridgeScoreHeader({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final totals = game.totals;
    final highest = totals.reduce((a, b) => a > b ? a : b);
    final started = game.canFinish;
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final column = (constraints.maxWidth - 40) / totals.length;
          return _TableRow(
            label: '',
            cells: [
              for (final (player, total) in totals.indexed)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _name(game.players[player], column < _narrowColumn),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$total',
                        style: TextStyle(
                          color: started && total == highest
                              ? AppColors.accent
                              : AppColors.textPrimary,
                          fontSize: column < _narrowColumn ? 16 : 20,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _name(String name, bool upright) {
    final text = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
    );
    if (!upright) return text;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 72),
      child: RotatedBox(quarterTurns: 3, child: text),
    );
  }
}

/// A round on one line, with unlikely scores in the warning colour.
class BridgeRoundRow extends StatelessWidget {
  final int number;
  final List<int> scores;
  final VoidCallback onPressed;

  const BridgeRoundRow({
    super.key,
    required this.number,
    required this.scores,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    onPressed: onPressed,
    child: _TableRow(
      label: '$number',
      cells: [for (final score in scores) _score(score)],
      icon: const Align(
        alignment: Alignment.centerRight,
        child: Icon(
          CupertinoIcons.pencil,
          size: 16,
          color: AppColors.textMuted,
          semanticLabel: 'Wijzigen',
        ),
      ),
    ),
  );

  Widget _score(int score) {
    final warned = scoreWarning(score, players: scores.length) != null;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        signed(score),
        semanticsLabel: warned ? '${signed(score)}, ongebruikelijk' : null,
        style: TextStyle(
          color: warned ? AppColors.warning : AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
