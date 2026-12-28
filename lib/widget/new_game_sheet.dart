import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../bridge/bridge_game.dart';
import '../colors.dart';
import '../spades/spades_game.dart';
import 'app_button.dart';
import 'app_page.dart';

/// Asks for the four players of a new game of Spades. Closes with their names
/// in team order: two players of the first team, then two of the second.
Future<List<String>?> showNewSpadesSheet(
  BuildContext context, {
  required List<String> suggestions,
}) => showCupertinoModalPopup<List<String>>(
  context: context,
  builder: (_) => NewGameSheet(
    title: 'Nieuw spel Spades',
    suggestions: suggestions,
    minPlayers: SpadesGame.playerCount,
    maxPlayers: SpadesGame.playerCount,
    inTeams: true,
  ),
);

/// Asks for the players of a new game of Boeren Bridge, in table order.
Future<List<String>?> showNewBridgeSheet(
  BuildContext context, {
  required List<String> suggestions,
}) => showCupertinoModalPopup<List<String>>(
  context: context,
  builder: (_) => NewGameSheet(
    title: 'Nieuw spel Boeren Bridge',
    suggestions: suggestions,
    minPlayers: BridgeGame.minPlayers,
    maxPlayers: BridgeGame.maxPlayers,
  ),
);

/// A form with a field per player, two on a row. It starts with four fields
/// and adds a row once all of them are filled in, up to [maxPlayers]. Fields
/// beyond [minPlayers] can stay empty.
class NewGameSheet extends StatefulWidget {
  final String title;

  /// Names to offer as a tap, most recent first.
  final List<String> suggestions;

  final int minPlayers;
  final int maxPlayers;

  /// Shows every row as a team.
  final bool inTeams;

  const NewGameSheet({
    super.key,
    required this.title,
    required this.suggestions,
    required this.minPlayers,
    required this.maxPlayers,
    this.inTeams = false,
  });

  @override
  State<NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState extends State<NewGameSheet> {
  late final _names = List.generate(
    widget.maxPlayers,
    (_) => TextEditingController(),
  );
  late final _focus = List.generate(widget.maxPlayers, (_) => FocusNode());

  /// How many fields there are. It only grows, so nothing moves up while
  /// someone clears a name.
  int _fields = 4;

  /// The field a tapped suggestion goes to. Tapping a suggestion can take the
  /// focus away, so the last focused field is remembered here.
  int _current = 0;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.maxPlayers; i++) {
      _names[i].addListener(_onNameChanged);
      _focus[i].addListener(() {
        if (_focus[i].hasFocus) _current = i;
      });
    }
  }

  @override
  void dispose() {
    for (final name in _names) {
      name.dispose();
    }
    for (final node in _focus) {
      node.dispose();
    }
    super.dispose();
  }

  String _name(int player) => _names[player].text.trim();

  /// The names that are filled in, without the empty fields between them.
  List<String> get _filled => [
    for (var i = 0; i < _fields; i++)
      if (_name(i).isNotEmpty) _name(i),
  ];

  bool _isUsed(String name) =>
      _filled.any((used) => used.toLowerCase() == name.toLowerCase());

  int get _firstEmpty =>
      Iterable<int>.generate(_fields)
          .firstWhere((player) => _name(player).isEmpty, orElse: () => -1);

  /// The empty fields that have to be filled in to reach enough players.
  Iterable<int> get _missing =>
      Iterable<int>.generate(_fields)
          .where((player) => _name(player).isEmpty)
          .take(math.max(0, widget.minPlayers - _filled.length));

  void _onNameChanged() => setState(() {
    if (_firstEmpty == -1) {
      _fields = math.min(_fields + 2, widget.maxPlayers);
    }
  });

  void _submit() {
    final missing = _missing.firstOrNull;
    if (missing == null) {
      Navigator.of(context).pop(_filled);
      return;
    }
    setState(() => _showErrors = true);
    _focus[missing].requestFocus();
  }

  /// The done key goes to the next field. It starts the game from the last
  /// one, or from an empty one when there are enough players.
  void _onDone(int player) {
    final enough = _name(player).isEmpty && _missing.isEmpty;
    if (player == _fields - 1 || enough) return _submit();
    _focus[player + 1].requestFocus();
  }

  void _fillIn(String name) {
    // A fast second tap can come before the used name is disabled.
    if (_isUsed(name)) return;
    final target = _name(_current).isEmpty ? _current : _firstEmpty;
    if (target == -1) return;
    _names[target].text = name;
    final next = _firstEmpty;
    if (next != -1) _focus[next].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: AppPage.maxWidth,
          maxHeight: (media.size.height - media.viewInsets.bottom) * 0.92,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var first = 0; first < _fields; first += 2)
                          _buildRow(first),
                        if (widget.suggestions.isNotEmpty) ...[
                          const SectionTitle('Eerder gespeeld'),
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final name in widget.suggestions)
                                _buildChip(name),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(label: 'Start spel', onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => Row(
    children: [
      Expanded(
        child: Text(
          widget.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.of(context).pop(),
        child: const Icon(
          CupertinoIcons.xmark,
          size: 18,
          color: AppColors.textSecondary,
          semanticLabel: 'Sluiten',
        ),
      ),
    ],
  );

  /// The fields of players [first] and the one after.
  Widget _buildRow(int first) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (first > 0) SizedBox(height: widget.inTeams ? 12 : 8),
      if (widget.inTeams) ...[
        Text(
          'Team ${first ~/ 2 + 1}',
          style: TextStyle(
            color: teamColor(first ~/ 2),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildField(first)),
          const SizedBox(width: 8),
          Expanded(child: _buildField(first + 1)),
        ],
      ),
    ],
  );

  Widget _buildField(int player) {
    final missing = _showErrors && _missing.contains(player);
    final last = player == widget.maxPlayers - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoTextField(
          controller: _names[player],
          focusNode: _focus[player],
          autofocus: player == 0,
          autocorrect: false,
          textCapitalization: TextCapitalization.words,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          onSubmitted: (_) => _onDone(player),
          placeholder: 'Speler ${(widget.inTeams ? player % 2 : player) + 1}',
          placeholderStyle: const TextStyle(color: AppColors.textMuted),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: missing ? AppColors.error : AppColors.secondary,
            ),
          ),
        ),
        if (missing)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Vul een naam in',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  /// Used names stay in place, so no other name moves under the finger.
  Widget _buildChip(String name) => CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: _isUsed(name) ? null : () => _fillIn(name),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _isUsed(name) ? null : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: _isUsed(name) ? AppColors.textMuted : AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
}
