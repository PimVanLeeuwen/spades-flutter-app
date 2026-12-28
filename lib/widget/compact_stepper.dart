import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';

/// A value with a minus and a plus button.
///
/// Vertical (plus on top) for one player's column, horizontal for a team.
/// A null callback disables that button.
class CompactStepper extends StatelessWidget {
  /// The value as shown, for example "3", "Nil" or a dash.
  final String value;

  /// What the value is, for screen readers: "Bod van Anna".
  final String label;
  final Axis direction;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const CompactStepper({
    super.key,
    required this.value,
    required this.label,
    required this.onMinus,
    required this.onPlus,
    this.direction = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    final vertical = direction == Axis.vertical;
    final minus = _button(CupertinoIcons.minus, '$label, minder', onMinus);
    final plus = _button(CupertinoIcons.plus, '$label, meer', onPlus);
    final text = Semantics(
      label: label,
      value: value,
      excludeSemantics: true,
      child: Text(
        value,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [plus, text, minus],
            )
          : Row(
              children: [
                minus,
                Expanded(child: text),
                plus,
              ],
            ),
    );
  }

  Widget _button(IconData icon, String semanticLabel, VoidCallback? onPressed) {
    final vertical = direction == Axis.vertical;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: vertical ? const Size(44, 36) : const Size(48, 40),
      onPressed: onPressed,
      child: Icon(
        icon,
        size: 16,
        semanticLabel: semanticLabel,
        color: onPressed == null ? AppColors.secondary : AppColors.accent,
      ),
    );
  }
}
