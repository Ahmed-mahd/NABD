import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/app.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/l10n/locale_controller.dart';
import 'package:nabd_patient/core/routing/app_router.dart';

void main() {
  test('the app defines exactly 26 screens with unique paths', () {
    expect(AppScreen.values, hasLength(26));
    final paths = AppScreen.values.map((s) => s.path).toSet();
    expect(paths, hasLength(26));
  });

  test('screens after sign-in are nested under Home; sign-in screens are not', () {
    expect(AppScreen.home.isInsideHome, isFalse);
    expect(AppScreen.login.isInsideHome, isFalse);
    expect(AppScreen.searchingDoctor.isInsideHome, isTrue);
    expect(AppScreen.profileSettings.isInsideHome, isTrue);
    // Screens 9–26 are exactly the ones inside Home.
    final inside = AppScreen.values.where((s) => s.isInsideHome).map((s) => s.number);
    expect(inside, List.generate(18, (i) => i + 9));
  });

  testWidgets('Back from a screen inside Home returns to Home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(NabdApp)));
    final router = container.read(appRouterProvider);
    String currentPath() => router.routerDelegate.currentConfiguration.uri.path;

    router.go(AppScreen.doctorAccepted.path);
    await tester.pumpAndSettle();
    expect(currentPath(), AppScreen.doctorAccepted.path);

    await tester.binding.handlePopRoute(); // simulates the Android Back button
    await tester.pumpAndSettle();
    expect(currentPath(), AppScreen.home.path);
  });

  test('LocaleController starts in Arabic and toggles to English and back', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(localeControllerProvider), const Locale('ar'));

    container.read(localeControllerProvider.notifier).toggle();
    expect(container.read(localeControllerProvider), const Locale('en'));

    container.read(localeControllerProvider.notifier).toggle();
    expect(container.read(localeControllerProvider), const Locale('ar'));
  });

  test('LocaleController ignores unsupported languages', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(localeControllerProvider.notifier).setLocale(const Locale('fr'));
    expect(container.read(localeControllerProvider), const Locale('ar'));
  });

  testWidgets('debug build opens on the screen index', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    expect(find.text('NABD – Screen index (debug)'), findsOneWidget);
    expect(find.text('Splash'), findsOneWidget);
  });

  testWidgets('placeholder shows Arabic text by default', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Splash'));
    await tester.pumpAndSettle();

    expect(find.text('قيد التطوير'), findsOneWidget);
    expect(find.text('شاشة رقم 1'), findsOneWidget);
  });

  testWidgets('language button switches the app to English', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Splash'));
    await tester.pumpAndSettle();

    expect(find.text('Under construction'), findsOneWidget);
    expect(find.text('Screen 1'), findsOneWidget);
  });
}