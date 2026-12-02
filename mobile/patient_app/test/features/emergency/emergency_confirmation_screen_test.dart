import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/features/emergency/presentation/emergency_confirmation_screen.dart';
import 'package:nabd_patient/l10n/l10n.dart';

/// Home with screen 9 and a stand-in assistant nested underneath,
/// like the real router.
Widget _app() {
  final router = GoRouter(
    initialLocation: '/home/emergency/confirm',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('HOME SCREEN')),
        routes: [
          GoRoute(
            path: 'emergency/confirm',
            builder: (_, _) => const EmergencyConfirmationScreen(),
          ),
          GoRoute(
            path: 'emergency/assistant',
            builder: (_, _) => const Scaffold(body: Text('ASSISTANT SCREEN')),
          ),
        ],
      ),
    ],
  );

  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    ),
  );
}

/// Use a phone-sized screen (1080 x 2400) so the whole ListView is built.
/// ListView only builds what's visible; on the default 800 x 600 test screen
/// the lower buttons wouldn't exist yet.
Future<void> _pumpOnPhoneScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the danger signs and the 123 button before the assistant',
      (tester) async {
    await _pumpOnPhoneScreen(tester);

    expect(find.text('Is this a life-threatening emergency?'), findsOneWidget);
    expect(find.text('has severe chest pain'), findsOneWidget);

    // Safety rule: 123 must sit ABOVE the assistant button.
    final callY = tester.getTopLeft(find.text('Call ambulance 123')).dy;
    final assistantY = tester.getTopLeft(find.text('Talk to the NABD assistant')).dy;
    expect(callY, lessThan(assistantY));
  });

  testWidgets('"Talk to the NABD assistant" opens the assistant', (tester) async {
    await _pumpOnPhoneScreen(tester);

    await tester.tap(find.text('Talk to the NABD assistant'));
    await tester.pumpAndSettle();

    expect(find.text('ASSISTANT SCREEN'), findsOneWidget);
  });

  testWidgets('"Not now" goes back to Home', (tester) async {
    await _pumpOnPhoneScreen(tester);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('HOME SCREEN'), findsOneWidget);
  });
}