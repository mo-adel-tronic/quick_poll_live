import 'package:material_ui/material_ui.dart';

import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'core/utils/responsive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const StarterApp());
}

/// Root widget for projects built on `flutter_clean_starter`.
class StarterApp extends StatelessWidget {
  const StarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Clean Starter',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const TemplateReadyPage(),
    );
  }
}

/// Minimal placeholder screen confirming Clean Architecture template readiness.
///
/// Replace `home` in [StarterApp] with your first feature page once your team
/// starts building `lib/features/<feature_name>/`.
class TemplateReadyPage extends StatelessWidget {
  const TemplateReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Clean Starter')),
      body: ResponsiveLayout(
        mobile: (context) => const _ReadinessContent(
          layoutLabel: 'Mobile Layout',
          maxWidth: 420,
        ),
        tablet: (context) => const _ReadinessContent(
          layoutLabel: 'Tablet Layout',
          maxWidth: 640,
        ),
        desktop: (context) => const _ReadinessContent(
          layoutLabel: 'Desktop Layout',
          maxWidth: 820,
        ),
      ),
    );
  }
}

class _ReadinessContent extends StatelessWidget {
  const _ReadinessContent({required this.layoutLabel, required this.maxWidth});

  final String layoutLabel;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 56,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Clean Architecture Template Ready',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Core errors, DioClient, GetIt DI, Material 3 theme, and '
                    'ResponsiveLayout are initialized and ready for feature '
                    'modules.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Chip(
                    avatar: const Icon(Icons.devices_outlined, size: 18),
                    label: Text(layoutLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
