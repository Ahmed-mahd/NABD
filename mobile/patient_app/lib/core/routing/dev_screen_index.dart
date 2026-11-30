import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';

/// Debug-only list of all 26 screens. Tap one to open it.
///
/// This is a development tool and progress tracker. It is registered in the
/// router only in debug builds, so it can never ship to patients.
class DevScreenIndex extends StatelessWidget {
  const DevScreenIndex({super.key});

  static const String path = '/dev';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NABD – Screen index (debug)')),
      body: ListView.separated(
        itemCount: AppScreen.values.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final screen = AppScreen.values[index];
          return ListTile(
            leading: CircleAvatar(child: Text('${screen.number}')),
            title: Text(screen.title),
            // Paths are code, so they always read left-to-right, even in Arabic.
            subtitle: Text(screen.path, textDirection: TextDirection.ltr),
            onTap: () => context.push(screen.path),
          );
        },
      ),
    );
  }
}