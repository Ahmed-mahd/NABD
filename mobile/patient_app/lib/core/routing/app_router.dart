import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/placeholder_screen.dart';
import 'app_routes.dart';
import 'dev_screen_index.dart';

/// The app's single [GoRouter], provided through Riverpod.
///
/// Being a provider lets the router later watch the auth state and redirect
/// (for example: signed out → login screen) without touching any screen.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: kDebugMode ? DevScreenIndex.path : AppScreen.splash.path,
    debugLogDiagnostics: kDebugMode,
    routes: [
      for (final screen in AppScreen.values)
        GoRoute(
          path: screen.path,
          name: screen.name,
          builder: (context, state) => PlaceholderScreen(screen: screen),
        ),
      if (kDebugMode)
        GoRoute(
          path: DevScreenIndex.path,
          builder: (context, state) => const DevScreenIndex(),
        ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Text(
          'Page not found: ${state.uri}',
          textDirection: TextDirection.ltr,
        ),
      ),
    ),
  );

  ref.onDispose(router.dispose);
  return router;
});