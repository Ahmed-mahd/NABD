import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../routing/app_routes.dart';

/// Temporary stand-in for a screen that hasn't been built yet.
/// Each real screen replaces its placeholder in the router.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.screen});

  final AppScreen screen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(screen.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${screen.number}',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.screenNumber(screen.number), style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                screen.title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(screen.path, textDirection: TextDirection.ltr),
              const SizedBox(height: 24),
              Text(l10n.underConstruction),
            ],
          ),
        ),
      ),
    );
  }
}