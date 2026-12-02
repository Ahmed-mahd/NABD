import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/features/home/presentation/home_screen.dart';
import 'package:nabd_patient/l10n/l10n.dart';

/// Home, with a stand-in page for every screen nested under it
/// (like the real router). Each stand-in shows `OPENED screenName`.
Widget _app() {
  final router = GoRouter(
    initialLocation: AppScreen.home.path,
    routes: [
      GoRoute(
        path: AppScreen.home.path,
        builder: (_, _) => const HomeScreen(),
        routes: [
          for (final screen in AppScreen.values)
            if (screen.isInsideHome)
              GoRoute(
                path: screen.path.substring(AppScreen.home.path.length + 1),
                builder: (_, _) => Scaffold(body: Text('OPENED ${screen.name}')),
              ),
        ],
      ),
    ],
  );

  return MaterialApp.router(
    routerConfig: router,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
  );
}

/// Phone-sized screen so the whole ListView is built (see screen 9 tests).
Future<void> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the emergency card comes before every other feature', (tester) async {
    await _pumpHome(tester);

    expect(find.text('Welcome to NABD'), findsOneWidget);

    final emergencyY = tester.getTopLeft(find.text('I need medical help now')).dy;
    expect(emergencyY, lessThan(tester.getTopLeft(find.text('NABD keychain')).dy));
    expect(emergencyY, lessThan(tester.getTopLeft(find.text('Doctors')).dy));
  });

  testWidgets('the emergency card opens screen 9', (tester) async {
    await _pumpHome(tester);

    await tester.tap(find.text('I need medical help now'));
    await tester.pumpAndSettle();

    expect(find.text('OPENED emergencyConfirmation'), findsOneWidget);
  });

  testWidgets('the keychain card opens pairing (screen 18)', (tester) async {
    await _pumpHome(tester);

    await tester.tap(find.text('NABD keychain'));
    await tester.pumpAndSettle();

    expect(find.text('OPENED keychainPairing'), findsOneWidget);
  });

  // One test per service row: Dart 3 record destructuring in a for loop.
  for (final (label, screen) in [
    ('Doctors', AppScreen.doctors),
    ('Appointments', AppScreen.appointments),
    ('Medical records', AppScreen.medicalRecords),
    ('Prescriptions', AppScreen.prescriptions),
    ('Nearby hospitals and pharmacies', AppScreen.nearbyServices),
  ]) {
    testWidgets('"$label" opens ${screen.name}', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.text('OPENED ${screen.name}'), findsOneWidget);
    });
  }

  testWidgets('app bar buttons open notifications and profile', (tester) async {
    await _pumpHome(tester);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('OPENED notifications'), findsOneWidget);
  });

  testWidgets('app bar profile button opens Profile & Settings', (tester) async {
    await _pumpHome(tester);

    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('OPENED profileSettings'), findsOneWidget);
  });
}
