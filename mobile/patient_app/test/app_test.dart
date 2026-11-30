import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/app.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/l10n/locale_controller.dart';

void main() {
  test('the app defines exactly 26 screens with unique paths', () {
    expect(AppScreen.values, hasLength(26));
    final paths = AppScreen.values.map((s) => s.path).toSet();
    expect(paths, hasLength(26));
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