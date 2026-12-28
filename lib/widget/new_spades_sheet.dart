import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import 'app_button.dart';
import 'app_page.dart';

/// Asks for the four players of a new game of Spades. Closes with their names
/// in team order: two players of the first team, then two of the second.
Future<List<String>?> showNewSpadesSheet(
  BuildContext context, {
  required List<String> suggestions,
}) => showCupertinoModalPopup<List<String>>(
  context: context,
  builder: (_) => NewSpadesSheet(suggestions: suggestions),
);

class NewSpadesSheet extends StatefulWidget {
  /// Names to offer as a tap, most recent first.
  final List<String> suggestions;

  const NewSpadesSheet({super.key, required this.suggestions});

  @override
  State<NewSpadesSheet> createState() => _NewSpadesSheetState();
}

class _NewSpadesSheetState extends State<NewSpadesSheet> {
  final _names = List.generate(4, (_) => TextEditingController());
  final _focus = List.generate(4, (_) => FocusNode());

  /// The field a tapped suggestion goes to. Tapping a suggestion can take the
  /// focus away, so the last focused field is remembered here.
  int _current = 0;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 4; i++) {
      _names[i].addListener(() => setState(() {}));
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

  bool _isUsed(String name) =>
      Iterable<int>.generate(4)
          .any((player) => _name(player).toLowerCase() == name.toLowerCase());

  int get _firstEmpty =>
      Iterable<int>.generate(4)
          .firstWhere((player) => _name(player).isEmpty, orElse: () => -1);

  void _submit() {
    final empty = _firstEmpty;
    if (empty == -1) {
      Navigator.of(context).pop([for (var i = 0; i < 4; i++) _name(i)]);
      return;
    }
    setState(() => _showErrors = true);
    _focus[empty].requestFocus();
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
                        _buildTeam(0, AppColors.teamA),
                        const SizedBox(height: 12),
                        _buildTeam(1, AppColors.teamB),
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
      const Expanded(
        child: Text(
          'Nieuw spel Spades',
          style: TextStyle(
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

  Widget _buildTeam(int team, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Team ${team + 1}',
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildField(team * 2)),
          const SizedBox(width: 8),
          Expanded(child: _buildField(team * 2 + 1)),
        ],
      ),
    ],
  );

  Widget _buildField(int player) {
    final missing = _showErrors && _name(player).isEmpty;
    final last = player == 3;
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
          onSubmitted: (_) =>
              last ? _submit() : _focus[player + 1].requestFocus(),
          placeholder: 'Speler ${player % 2 + 1}',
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
