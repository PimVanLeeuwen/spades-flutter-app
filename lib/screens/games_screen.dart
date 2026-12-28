import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../bridge/bridge_game.dart';
import '../colors.dart';
import '../games/game_text.dart';
import '../games/saved_game.dart';
import '../games/saved_games.dart';
import '../spades/spades_game.dart';
import '../widget/app_card.dart';
import '../widget/app_page.dart';
import '../widget/confirm_delete.dart';

/// All saved games: open ones first, then the finished ones with their winner.
/// Both most recently changed first.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(savedGamesProvider).value ?? const [];
    List<Widget> section(String title, Iterable<SavedGame> games) => [
      if (games.isNotEmpty) SectionTitle(title),
      for (final game in games)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _GameRow(
            game: game,
            onDelete: () => _confirmDelete(context, ref, game),
          ),
        ),
    ];
    return AppPage(
      title: 'Eerdere spellen',
      onBack: () => context.canPop() ? context.pop() : context.go('/'),
      children: [
        if (games.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Text(
              'Nog geen spellen',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ),
        ...section('Nog bezig', games.where((game) => !game.isFinished)),
        ...section('Afgelopen', games.where((game) => game.isFinished)),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavedGame game,
  ) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Spel verwijderen?',
      message: '${gameTitle(game)}. Dit kan niet ongedaan worden.',
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(savedGamesProvider.notifier).delete(game.id);
  }
}

class _GameRow extends StatelessWidget {
  final SavedGame game;
  final VoidCallback onDelete;

  const _GameRow({required this.game, required this.onDelete});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
    onPressed: () => context.push(gameRoute(game)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              switch (game) {
                final SpadesGame game => _SpadesResult(game: game),
                final BridgeGame game => _BridgeResult(game: game),
                _ => Text(
                  gameTitle(game),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              },
              const SizedBox(height: 2),
              Text(
                '${gameSubtitle(game)}, ${dateText(game.updatedAt)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onDelete,
          child: const Icon(
            CupertinoIcons.trash,
            size: 18,
            color: AppColors.textMuted,
            semanticLabel: 'Verwijderen',
          ),
        ),
      ],
    ),
  );
}

/// Both teams with their score.
class _SpadesResult extends StatelessWidget {
  final SpadesGame game;

  const _SpadesResult({required this.game});

  @override
  Widget build(BuildContext context) {
    final winner = game.winner;
    final last = game.results.lastOrNull;
    final scores = [last?.$1.score ?? 0, last?.$2.score ?? 0];
    return Column(
      children: [
        for (final (team, score) in scores.indexed)
          _ScoreRow(
            name: teamName(game, team),
            score: score,
            color: teamColor(team),
            isWinner: winner == team,
            isLoser: winner != null && winner != team,
          ),
      ],
    );
  }
}

/// The winners with their score, then the others from high to low. While the
/// game goes on: everyone, in table order.
class _BridgeResult extends StatelessWidget {
  final BridgeGame game;

  const _BridgeResult({required this.game});

  @override
  Widget build(BuildContext context) {
    final totals = game.totals;
    final winners = game.winners;
    final others = [
      for (var player = 0; player < totals.length; player++)
        if (!winners.contains(player)) player,
    ];
    if (winners.isNotEmpty) {
      others.sort((a, b) => totals[b].compareTo(totals[a]));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (winners.isNotEmpty)
          _ScoreRow(
            name: listOf([for (final winner in winners) game.players[winner]]),
            score: totals[winners.first],
            color: AppColors.accent,
            isWinner: true,
          ),
        if (others.isNotEmpty)
          Text(
            [
              for (final player in others)
                '${game.players[player]} ${totals[player]}',
            ].join(', '),
            style: TextStyle(
              color: winners.isEmpty
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }
}

/// A name with its score. The winner stands out and has a spade.
class _ScoreRow extends StatelessWidget {
  final String name;
  final int score;
  final Color color;
  final bool isWinner;
  final bool isLoser;

  const _ScoreRow({
    required this.name,
    required this.score,
    required this.color,
    this.isWinner = false,
    this.isLoser = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: isLoser ? AppColors.textSecondary : AppColors.textPrimary,
      fontSize: 15,
      fontWeight: isWinner ? FontWeight.w600 : FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(child: Text(name, style: style)),
                if (isWinner)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(
                      CupertinoIcons.suit_spade_fill,
                      size: 14,
                      color: color,
                      semanticLabel: 'Gewonnen',
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$score', style: style),
        ],
      ),
    );
  }
}
