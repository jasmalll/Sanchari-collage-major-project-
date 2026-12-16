import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Centered, scrollable, width-limited layout shared by the auth screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.showBack = false,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: showBack
          ? AppBar(
              leading: BackButton(onPressed: onBack),
              backgroundColor: Colors.transparent,
              elevation: 0,
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Text(title, style: theme.textTheme.headlineSmall),
                  if (subtitle != null)
                    Text(subtitle!, style: theme.textTheme.bodyMedium),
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
