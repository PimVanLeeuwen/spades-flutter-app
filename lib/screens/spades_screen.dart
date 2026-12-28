import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../spades/spades_game.dart';
import '../spades/spades_hand.dart';
import '../spades/spades_rules.dart';
import '../widget/app_button.dart';
import '../widget/app_card.dart';
import '../widget/hand_editor.dart';
import '../widget/spades_score_header.dart';
import '../widget/spades_win_card.dart';
import 'game_screen_state.dart';

/// Keeps the score of one game of Spades.
class SpadesScreen extends ConsumerStatefulWidget {
  final String gameId;

  const SpadesScreen({super.key, required this.gameId});

  @override
  ConsumerState<SpadesScreen> createState() => _SpadesScreenState();
}

class _SpadesScreenState extends GameScreenState<SpadesGame, SpadesScreen> {
  /// The finished hand that is being corrected, and its unsaved new version.
  int? _editedIndex;
  SpadesHand _draft = const SpadesHand();

  @override
  String get gameId => widget.gameId;

  @override
  String get title => 'Spades';

  Future<void> _editOpenHand(HandChange edit) async {
    var nilDecided = false;
    await change((game) {
      final hand = edit(game.openHand);
      nilDecided =
          game.openHand.problems.contains(HandProblem.nilUndecided) &&
          !hand.problems.contains(HandProblem.nilUndecided);
      return game.withOpenHand(hand);
    });
    // The extra row for nil can have pushed the button off the screen.
    if (nilDecided) scrollToEnd();
  }

  Future<void> _finishHand() async {
    await change(
      (game) => game.openHand.isComplete && !game.isFinished
          ? game.finishOpenHand()
          : game,
    );
    scrollToEnd();
  }

  void _startEditing(int index, SpadesHand hand) => setState(() {
    _editedIndex = index;
    _draft = hand;
  });

  void _stopEditing() => setState(() => _editedIndex = null);

  void _saveEdit(int index) {
    final corrected = _draft;
    _stopEditing();
    change((game) => game.withCorrectedHand(index, corrected));
  }

  Future<void> _deleteHand(int index) async {
    if (!await confirmDeleteRound(index)) return;
    _stopEditing();
    await change((game) => game.withoutHand(index));
  }

  @override
  Widget buildHeader(SpadesGame game) => SpadesScoreHeader(game: game);

  @override
  List<Widget> buildRounds(SpadesGame game) {
    final results = game.results;
    return [
      for (final (index, hand) in game.hands.indexed) ...[
        if (index == _editedIndex)
          _buildEditedHand(game, index, results)
        else
          _FinishedHand(
            number: index + 1,
            result: results[index],
            onPressed: () => _startEditing(index, hand),
          ),
        const SizedBox(height: 6),
      ],
      if (game.winner case final winner?)
        SpadesWinCard(game: game, winner: winner)
      else
        _buildOpenHand(game, results.lastOrNull),
    ];
  }

  Widget _buildOpenHand(SpadesGame game, (TeamResult, TeamResult)? before) {
    final hand = game.openHand;
    final number = game.hands.length + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HandCard(
          number: number,
          hand: hand,
          editor: HandEditor(
            players: game.players,
            hand: hand,
            result: _preview(hand, before),
            onChange: _editOpenHand,
          ),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Ronde $number afronden',
          onPressed: hand.isComplete ? _finishHand : null,
        ),
      ],
    );
  }

  Widget _buildEditedHand(
    SpadesGame game,
    int index,
    List<(TeamResult, TeamResult)> results,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _HandCard(
        number: index + 1,
        hand: _draft,
        editor: HandEditor(
          players: game.players,
          hand: _draft,
          result: _preview(_draft, index == 0 ? null : results[index - 1]),
          onChange: (edit) => setState(() => _draft = edit(_draft)),
        ),
      ),
      const SizedBox(height: 8),
      EditActions(
        onSave: _draft.isComplete ? () => _saveEdit(index) : null,
        onCancel: _stopEditing,
        onDelete: () => _deleteHand(index),
      ),
    ],
  );

  /// What [hand] scores on top of the results [before] it.
  static (TeamResult, TeamResult)? _preview(
    SpadesHand hand,
    (TeamResult, TeamResult)? before,
  ) => !hand.isComplete
      ? null
      : (
          scoreTeamHand(
            hand.firstTeam,
            scoreBefore: before?.$1.score ?? 0,
            openBagsBefore: before?.$1.openBags ?? 0,
          ),
          scoreTeamHand(
            hand.secondTeam,
            scoreBefore: before?.$2.score ?? 0,
            openBagsBefore: before?.$2.openBags ?? 0,
          ),
        );
}

/// The card around a hand that can be edited, with a hint on what is missing.
class _HandCard extends StatelessWidget {
  final int number;
  final SpadesHand hand;
  final Widget editor;

  const _HandCard({
    required this.number,
    required this.hand,
    required this.editor,
  });

  /// The first thing to solve, in the order in which a hand is played.
  String? get _hint {
    final problems = hand.problems;
    return switch (null) {
      _ when problems.contains(HandProblem.bidMissing) => 'Vul ieders bod in',
      _ when problems.contains(HandProblem.tricksMissing) => 'Vul de slagen in',
      _ when problems.contains(HandProblem.nilUndecided) =>
        'Nil gehaald of mislukt?',
      _ when problems.contains(HandProblem.nilContradictsTricks) =>
        'Nil past niet bij de slagen',
      _ when problems.contains(HandProblem.tricksDoNotAddUp) =>
        'Samen geen $tricksPerHand slagen',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hint;
    final wrong = hand.problems.contains(HandProblem.nilContradictsTricks);
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Ronde $number',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hint ?? '',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: wrong ? AppColors.warning : AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          editor,
        ],
      ),
    );
  }
}

/// A finished hand on one line: points of the hand and the score after it.
class _FinishedHand extends StatelessWidget {
  final int number;
  final (TeamResult, TeamResult) result;
  final VoidCallback onPressed;

  const _FinishedHand({
    required this.number,
    required this.result,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    onPressed: onPressed,
    child: Row(
      children: [
        SizedBox(
          width: 68,
          child: Text(
            'Ronde $number',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Expanded(child: _team(result.$1)),
        Expanded(child: _team(result.$2)),
        const Icon(
          CupertinoIcons.pencil,
          size: 16,
          color: AppColors.textMuted,
          semanticLabel: 'Wijzigen',
        ),
      ],
    ),
  );

  Widget _team(TeamResult team) => Row(
    children: [
      _number(
        signed(team.handTotal),
        pointsColor(team.handTotal),
        FontWeight.w600,
      ),
      _number('${team.score}', AppColors.textSecondary, FontWeight.w400),
    ],
  );

  /// Right-aligned digits of equal width, so the rounds form neat columns.
  static Widget _number(String text, Color color, FontWeight weight) =>
      Flexible(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 48),
          alignment: Alignment.centerRight,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: weight,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
}
