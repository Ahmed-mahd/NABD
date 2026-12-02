import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/features/vital_signs/data/keychain_repository_provider.dart';
import 'package:nabd_patient/features/vital_signs/data/mock_keychain_repository.dart';
import 'package:nabd_patient/features/vital_signs/presentation/keychain_pairing_screen.dart';
import 'package:nabd_patient/features/vital_signs/presentation/keychain_status_screen.dart';
import 'package:nabd_patient/l10n/l10n.dart';

const _step = Duration(milliseconds: 100);

/// Home with the two keychain screens nested under it, like the real router.
Future<void> _pumpApp(
  WidgetTester tester,
  MockKeychainRepository repository,
  AppScreen start,
) async {
  // Phone-sized screen so every ListView item is built.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: start.path,
    routes: [
      GoRoute(
        path: AppScreen.home.path,
        builder: (_, _) => const Scaffold(body: Text('HOME SCREEN')),
        routes: [
          GoRoute(
            path: 'keychain/pair',
            builder: (_, _) => const KeychainPairingScreen(),
          ),
          GoRoute(
            path: 'keychain/status',
            builder: (_, _) => const KeychainStatusScreen(),
          ),
        ],
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [keychainRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
      ),
    ),
  );
  await tester.pump();
}

/// Moves fake time forward, then lets streams and rebuilds settle.
/// (pumpAndSettle can't be used: the scanning spinner animates forever.)
Future<void> _advance(WidgetTester tester, [Duration by = _step]) async {
  await tester.pump(by);
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Screen 18 – pairing', () {
    testWidgets('finds keychains, connects, then shows live vitals', (tester) async {
      final repository = MockKeychainRepository(
        stepDelay: _step,
        readingInterval: const Duration(hours: 1),
      );
      await _pumpApp(tester, repository, AppScreen.keychainPairing);

      expect(find.text('Searching for nearby devices…'), findsOneWidget);

      await _advance(tester);
      await _advance(tester);
      await _advance(tester);
      expect(find.text('NABD-A1B2'), findsOneWidget);
      expect(find.text('NABD-C3D4'), findsOneWidget);
      expect(find.text('Search again'), findsOneWidget);

      await tester.tap(find.text('Connect').first);
      await _advance(tester);
      await _advance(tester, const Duration(milliseconds: 500)); // page transition

      expect(find.text('Connected'), findsOneWidget);
      expect(find.textContaining('bpm'), findsOneWidget);

      repository.dispose();
      await tester.pump();
    });

    testWidgets('nothing nearby shows a message and lets you search again',
        (tester) async {
      final repository = MockKeychainRepository(stepDelay: _step, findsDevices: false);
      await _pumpApp(tester, repository, AppScreen.keychainPairing);

      await _advance(tester);
      expect(
        find.text('No keychain found. Make sure it is turned on and close to your phone.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Search again'));
      await _advance(tester, Duration.zero);
      expect(find.text('Searching for nearby devices…'), findsOneWidget);

      await _advance(tester); // let the second scan finish
      repository.dispose();
      await tester.pump();
    });

    testWidgets('a failed connection shows an error and stays on the screen',
        (tester) async {
      final repository = MockKeychainRepository(stepDelay: _step, failConnection: true);
      await _pumpApp(tester, repository, AppScreen.keychainPairing);

      await _advance(tester);
      await _advance(tester);
      await _advance(tester);
      await tester.tap(find.text('Connect').first);
      await _advance(tester);

      expect(
        find.text("Couldn't connect to the keychain. Please try again."),
        findsOneWidget,
      );
      expect(find.text('NABD-A1B2'), findsOneWidget);

      // Let the SnackBar time out so no timers are left running.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      repository.dispose();
      await tester.pump();
    });
  });

  group('Screen 19 – status and live vitals', () {
    testWidgets('when not connected, offers to connect', (tester) async {
      final repository = MockKeychainRepository(stepDelay: _step);
      await _pumpApp(tester, repository, AppScreen.keychainStatus);
      await _advance(tester, Duration.zero);

      expect(find.text('Keychain not connected'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Connect keychain'));
      await _advance(tester, const Duration(milliseconds: 500));
      expect(find.byType(KeychainPairingScreen), findsOneWidget);

      // Let the scan on the pairing screen finish.
      await _advance(tester);
      await _advance(tester);
      await _advance(tester);
      repository.dispose();
      await tester.pump();
    });

    testWidgets('when connected, shows the device and readings; disconnect works',
        (tester) async {
      final repository = MockKeychainRepository(
        stepDelay: Duration.zero,
        readingInterval: const Duration(hours: 1),
      );
      await tester.runAsync(() => repository.connect('mock-a1b2'));
      await _pumpApp(tester, repository, AppScreen.keychainStatus);
      await _advance(tester, Duration.zero);

      expect(find.text('NABD-A1B2'), findsOneWidget);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('Heart rate'), findsOneWidget);
      expect(find.textContaining('bpm'), findsOneWidget);
      expect(find.textContaining('°C'), findsOneWidget);
      expect(find.textContaining('prototype'), findsOneWidget);

      await tester.tap(find.text('Disconnect'));
      await _advance(tester, Duration.zero);
      expect(find.text('Keychain not connected'), findsOneWidget);

      repository.dispose();
      await tester.pump();
    });

    testWidgets('no skin contact is shown as text, never as a number',
        (tester) async {
      final repository = MockKeychainRepository(
        stepDelay: Duration.zero,
        readingInterval: const Duration(hours: 1),
        noContact: true,
      );
      await tester.runAsync(() => repository.connect('mock-a1b2'));
      await _pumpApp(tester, repository, AppScreen.keychainStatus);
      await _advance(tester, Duration.zero);

      expect(find.text('Sensor not touching the skin'), findsNWidgets(2));
      expect(find.textContaining('bpm'), findsNothing);

      repository.dispose();
      await tester.pump();
    });
  });
}
