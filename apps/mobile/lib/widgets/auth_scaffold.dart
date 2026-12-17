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
    this.showSkyline = false,
  });

  final bool showSkyline;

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
      bottomNavigationBar: showSkyline &&
              theme.brightness == Brightness.light &&
              MediaQuery.viewInsetsOf(context).bottom == 0 &&
              MediaQuery.sizeOf(context).height > 700
          ? ExcludeSemantics(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Colors.transparent, Colors.black],
                ).createShader(r),
                child: Image.asset('assets/splash/skyline_light.jpg', height: 96, width: double.infinity, fit: BoxFit.cover),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 350),
                curve: AppMotion.curve,
                builder: (_, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
                ),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      Column(children: [
                        Image.asset(
                          theme.brightness == Brightness.dark ? 'assets/splash/logo.png' : 'assets/splash/logo_light.png',
                          height: 72,
                          excludeFromSemantics: true,
                        ),
                        Text('Sanchari', style: theme.textTheme.headlineSmall),
                        Text('Travel Smart • Explore More', style: theme.textTheme.bodySmall),
                      ]),
                      Text(title, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                      if (subtitle != null)
                        Text(subtitle!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
