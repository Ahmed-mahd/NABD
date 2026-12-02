import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/emergency/presentation/doctor_accepted_screen.dart';
import '../../features/emergency/presentation/emergency_confirmation_screen.dart';
import '../../features/emergency/presentation/searching_doctor_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/vital_signs/presentation/keychain_pairing_screen.dart';
import '../../features/vital_signs/presentation/keychain_status_screen.dart';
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
      // Screens before sign-in: top level.
      for (final screen in AppScreen.values)
        if (!screen.isInsideHome && screen != AppScreen.home)
          _route(screen, screen.path),

      // Home, with every in-app screen nested beneath it. Nesting is what
      // makes go_router put Home underneath them in the back stack.
      GoRoute(
        path: AppScreen.home.path,
        name: AppScreen.home.name,
        builder: (context, state) => _buildScreen(AppScreen.home, state),
        routes: [
          for (final screen in AppScreen.values)
            if (screen.isInsideHome)
              // Child paths are relative: '/home/doctors' → 'doctors'.
              _route(screen, screen.path.substring(AppScreen.home.path.length + 1)),
        ],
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

GoRoute _route(AppScreen screen, String path) {
  return GoRoute(
    path: path,
    name: screen.name,
    builder: (context, state) => _buildScreen(screen, state),
  );
}

/// Real screens replace their placeholders here, one at a time.
Widget _buildScreen(AppScreen screen, GoRouterState state) {
  return switch (screen) {
    AppScreen.home => const HomeScreen(),
    AppScreen.emergencyConfirmation => const EmergencyConfirmationScreen(),
    AppScreen.searchingDoctor => SearchingDoctorScreen(
        // SECURITY: a caseId read from a URL is untrusted input. The backend
        // must verify that the signed-in patient owns this case.
        // TODO(ali): remove the 'demo-case' default once screen 11 passes a real caseId.
        caseId: state.uri.queryParameters['caseId'] ?? 'demo-case',
      ),
    AppScreen.doctorAccepted => DoctorAcceptedScreen(
        // SECURITY: untrusted input. The backend must verify the patient owns this request.
        requestId: state.uri.queryParameters['requestId'],
      ),
    AppScreen.keychainPairing => const KeychainPairingScreen(),
    AppScreen.keychainStatus => const KeychainStatusScreen(),
    _ => PlaceholderScreen(screen: screen),
  };
}