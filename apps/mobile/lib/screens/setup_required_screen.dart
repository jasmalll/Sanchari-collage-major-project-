import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    const Icon(Icons.settings_suggest, size: 48),
                    Text('Setup required', style: Theme.of(context).textTheme.headlineSmall),
                    Text(message),
                    const SelectableText(
                      'flutter run \\\n'
                      '  --dart-define=SUPABASE_URL=https://<project>.supabase.co \\\n'
                      '  --dart-define=SUPABASE_ANON_KEY=<publishable key>',
                    ),
                    const Text('Never use the service_role key in a client build.'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
