import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';

/// The main action of a screen, over the full width.
class AppButton extends StatelessWidget {
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  const AppButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: AppColors.accent,
      disabledColor: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(10),
      onPressed: onPressed,
      child: Text(
        label,
        style: TextStyle(
          color: onPressed == null ? AppColors.textMuted : AppColors.primary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
