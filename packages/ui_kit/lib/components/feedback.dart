import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';

abstract final class SanchariConfirmDialog {
  static Future<bool> show(BuildContext context, {required String title, required String message, String confirmLabel = 'Confirm'}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          SanchariGhostButton(label: 'Cancel', onPressed: () => Navigator.pop(context, false)),
          SanchariPrimaryButton(label: confirmLabel, onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    return result ?? false;
  }
}

abstract final class SanchariBottomSheet {
  static Future<T?> show<T>(BuildContext context, {required Widget child}) => showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom),
          child: child,
        ),
      );
}

abstract final class SanchariToast {
  static void success(BuildContext context, String message) => _show(context, message, Icons.check_circle, 'Success');
  static void error(BuildContext context, String message) => _show(context, message, Icons.error, 'Error');
  static void info(BuildContext context, String message) => _show(context, message, Icons.info, 'Info');

  static void _show(BuildContext context, String message, IconData icon, String kind) {
    final color = Theme.of(context).colorScheme.onInverseSurface;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(spacing: AppSpacing.sm, children: [
          Icon(icon, color: color, semanticLabel: kind),
          Expanded(child: Text(message)),
        ]),
      ));
  }
}
