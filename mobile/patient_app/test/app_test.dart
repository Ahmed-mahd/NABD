import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabd_patient/app.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';

void main() {
  test('the app defines exactly 26 screens with unique paths', () {
    expect(AppScreen.values, hasLength(26));
    final paths = AppScreen.values.map((s) => s.path).toSet();
    expect(paths, hasLength(26));
  });

  testWidgets('debug build opens on the screen index', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    expect(find.text('NABD – Screen index (debug)'), findsOneWidget);
    expect(find.text('Splash'), findsOneWidget);
  });

  testWidgets('tapping a screen in the index opens its placeholder',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NabdApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Splash'));
    await tester.pumpAndSettle();

    expect(find.text('قيد التطوير'), findsOneWidget);
  });
}