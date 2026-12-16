import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';

Widget _content(String label, IconData? icon, bool isLoading) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Loading'),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (isLoading || icon != null) const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(label)),
      ],
    );

class SanchariPrimaryButton extends StatelessWidget {
  const SanchariPrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: _content(label, icon, isLoading),
      );
}

class SanchariSecondaryButton extends StatelessWidget {
  const SanchariSecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: _content(label, icon, isLoading),
      );
}

class SanchariGhostButton extends StatelessWidget {
  const SanchariGhostButton({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: isLoading ? null : onPressed,
        child: _content(label, icon, isLoading),
      );
}
