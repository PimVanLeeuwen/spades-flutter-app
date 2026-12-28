import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../games/recent_players.dart';
import '../games/saved_games.dart';
import '../widget/app_card.dart';
import '../widget/app_page.dart';
import '../widget/new_spades_sheet.dart';

/// The start of the app: continue the last game, start one, or look back.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(savedGamesProvider).value ?? const [];
    final lastGame = games.where((game) => !game.isFinished).firstOrNull;

    return AppPage(
      title: 'Scorebord',
      children: [
        if (lastGame != null) ...[
          const SectionTitle('Verder spelen'),
          _LinkCard(
            icon: CupertinoIcons.play_fill,
            title: gameTitle(lastGame),
            subtitle: gameSubtitle(lastGame),
            onPressed: () => context.push(gameRoute(lastGame)),
          ),
        ],
        const SectionTitle('Nieuw spel'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _GameCard(
                  icon: CupertinoIcons.suit_spade_fill,
                  color: AppColors.accent,
                  title: 'Spades',
                  subtitle: 'Twee teams, tot 500',
                  onPressed: () => _startSpades(context, ref),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: _GameCard(
                  icon: CupertinoIcons.table,
                  color: AppColors.textMuted,
                  title: 'Boeren Bridge',
                  subtitle: 'Binnenkort',
                  onPressed: null,
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Terugkijken'),
        _LinkCard(
          icon: CupertinoIcons.list_bullet,
          title: 'Eerdere spellen',
          subtitle: games.isEmpty
              ? 'Nog geen spellen'
              : countOf(games.length, 'spel', 'spellen'),
          onPressed: () => context.push('/games'),
        ),
        const SizedBox(height: 24),
        const Text(
          'Gemaakt door Pim van Leeuwen',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  Future<void> _startSpades(BuildContext context, WidgetRef ref) async {
    final names = await showNewSpadesSheet(
      context,
      suggestions: recentPlayers([
        for (final game in ref.read(savedGamesProvider).value ?? const [])
          game.players,
      ]),
    );
    if (names == null) return;
    final game = await ref.read(savedGamesProvider.notifier).startSpades(names);
    if (context.mounted) context.push(gameRoute(game));
  }
}

const _titleStyle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 15,
  fontWeight: FontWeight.w600,
);
const _subtitleStyle = TextStyle(
  color: AppColors.textSecondary,
  fontSize: 13,
  // Text inside a button is semi-bold by default.
  fontWeight: FontWeight.w400,
);

/// A row that leads to another screen.
class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  const _LinkCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    onPressed: onPressed,
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _titleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: _subtitleStyle),
            ],
          ),
        ),
        const Icon(
          CupertinoIcons.chevron_right,
          size: 16,
          color: AppColors.textMuted,
        ),
      ],
    ),
  );
}

/// Starts a new game of one kind.
class _GameCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onPressed;

  const _GameCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    onPressed: onPressed,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 10),
        Text(
          title,
          style: onPressed == null
              ? _titleStyle.copyWith(color: AppColors.textMuted)
              : _titleStyle,
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: _subtitleStyle),
      ],
    ),
  );
}
