import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Centered card used by the pre-dashboard screens.
class AdminCardLayout extends StatelessWidget {
  const AdminCardLayout({super.key, required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SanchariSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Icon(Icons.explore, color: theme.colorScheme.primary),
                      Text('Sanchari Admin', style: theme.textTheme.titleMedium),
                    ],
                  ),
                  Text(title, style: theme.textTheme.headlineSmall),
                  if (subtitle != null) Text(subtitle!),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
