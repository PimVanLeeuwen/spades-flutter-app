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

/// A less important action, without a surface.
class AppTextButton extends StatelessWidget {
  final String label;
  final Color color;

  /// Null disables the button.
  final VoidCallback? onPressed;

  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    onPressed: onPressed,
    child: Text(
      label,
      style: TextStyle(
        color: onPressed == null ? AppColors.textMuted : color,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
}

/// What to do with a changed round: save, cancel or delete it.
class EditActions extends StatelessWidget {
  /// Null while the round cannot be saved.
  final VoidCallback? onSave;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const EditActions({
    super.key,
    required this.onSave,
    required this.onCancel,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppButton(label: 'Wijziging opslaan', onPressed: onSave),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          AppTextButton(label: 'Annuleren', onPressed: onCancel),
          AppTextButton(
            label: 'Ronde verwijderen',
            color: AppColors.error,
            onPressed: onDelete,
          ),
        ],
      ),
    ],
  );
}
