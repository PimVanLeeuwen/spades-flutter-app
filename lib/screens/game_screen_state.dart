import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../colors.dart';
import '../games/saved_game.dart';
import '../games/saved_games.dart';
import '../widget/app_card.dart';
import '../widget/app_page.dart';
import '../widget/confirm_delete.dart';
import '../widget/message_page.dart';

/// What the score screens of both games share: finding the game, saving every
/// change at once, and keeping the current round in view.
abstract class GameScreenState<
  G extends SavedGame,
  W extends ConsumerStatefulWidget
>
    extends ConsumerState<W> {
  final _scroll = ScrollController();
  bool _scrolledToEnd = false;
  bool _saveFailed = false;

  String get gameId;
  String get title;

  /// Stays in view above the rounds.
  Widget buildHeader(G game);

  /// The rounds, and what comes after them.
  List<Widget> buildRounds(G game);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  G? _find(List<SavedGame>? games) =>
      games?.whereType<G>().where((game) => game.id == gameId).firstOrNull;

  bool get _isFinished =>
      _find(ref.read(savedGamesProvider).value)?.isFinished ?? false;

  Future<void> change(G Function(G game) change) async {
    final wasFinished = _isFinished;
    var failed = false;
    try {
      await ref.read(savedGamesProvider.notifier).change<G>(gameId, change);
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    if (failed != _saveFailed) setState(() => _saveFailed = failed);
    // A correction can decide the game too, so bring the result into view.
    if (!wasFinished && _isFinished) scrollToEnd();
  }

  void scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
  });

  /// Asks before the round at [index] goes. True when the user agrees.
  Future<bool> confirmDeleteRound(int index) async =>
      await confirmDelete(
        context,
        title: 'Ronde ${index + 1} verwijderen?',
        message: 'De score wordt opnieuw berekend.',
      ) &&
      mounted;

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(savedGamesProvider);
    final game = _find(games.value);
    if (game == null) {
      if (games.isLoading) return AppPage(title: title, children: const []);
      return MessagePage(
        title: title,
        message: 'Dit spel staat niet op dit apparaat.',
        buttonLabel: 'Naar het begin',
        onPressed: () => context.go('/'),
      );
    }
    if (!_scrolledToEnd) {
      _scrolledToEnd = true;
      scrollToEnd();
    }
    return AppPage(
      title: title,
      onBack: () => context.canPop() ? context.pop() : context.go('/'),
      controller: _scroll,
      header: buildHeader(game),
      children: [if (_saveFailed) _buildSaveError(), ...buildRounds(game)],
    );
  }

  Widget _buildSaveError() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppCard(
      onPressed: () =>
          change((game) => game.withUpdatedAt(DateTime.now()) as G),
      child: const Text(
        'Opslaan is niet gelukt. Tik om het opnieuw te proberen.',
        style: TextStyle(
          color: AppColors.error,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
}
