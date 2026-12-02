import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/features/emergency/data/emergency_repository_provider.dart';
import 'package:nabd_patient/features/emergency/data/mock_emergency_repository.dart';
import 'package:nabd_patient/features/emergency/domain/emergency_repository.dart';
import 'package:nabd_patient/features/emergency/presentation/doctor_accepted_screen.dart';
import 'package:nabd_patient/l10n/l10n.dart';

Widget _app(EmergencyRepository repository, String location) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppScreen.doctorAccepted.path,
        builder: (_, state) =>
            DoctorAcceptedScreen(requestId: state.uri.queryParameters['requestId']),
      ),
      GoRoute(
        path: AppScreen.videoConsultation.path,
        builder: (_, state) =>
            Scaffold(body: Text('VIDEO ${state.uri.queryParameters['requestId']}')),
      ),
      GoRoute(
        path: AppScreen.home.path,
        builder: (_, _) => const Scaffold(body: Text('HOME SCREEN')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [emergencyRepositoryProvider.overrideWithValue(repository)],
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

void main() {
  testWidgets('shows the accepting doctor and starts the video consultation',
      (tester) async {
    final repository = MockEmergencyRepository(stepDelay: Duration.zero);
    // runAsync: run real async code (the mock's timers) inside a widget test.
    final requestId = await tester.runAsync(() async {
      final id = await repository.createRequest(caseId: 'case-1');
      await repository.watchRequest(id).last; // wait until a doctor accepts
      return id;
    });

    await tester.pumpWidget(_app(
      repository,
      Uri(
        path: AppScreen.doctorAccepted.path,
        queryParameters: {'requestId': requestId!},
      ).toString(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('A doctor accepted your request'), findsOneWidget);
    expect(find.text('د. تجريبي (Mock Doctor)'), findsOneWidget);
    expect(find.text('Call ambulance 123'), findsOneWidget);

    await tester.tap(find.text('Start video consultation'));
    await tester.pumpAndSettle();
    expect(find.text('VIDEO $requestId'), findsOneWidget);
  });

  testWidgets('a missing request id shows "not found" and a way home',
      (tester) async {
    await tester.pumpWidget(
      _app(MockEmergencyRepository(), AppScreen.doctorAccepted.path),
    );
    await tester.pumpAndSettle();

    expect(find.text('This request could not be found.'), findsOneWidget);
    expect(find.text('A doctor accepted your request'), findsNothing);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.text('HOME SCREEN'), findsOneWidget);
  });

  testWidgets('an unknown request id never claims a doctor accepted',
      (tester) async {
    await tester.pumpWidget(_app(
      MockEmergencyRepository(),
      '${AppScreen.doctorAccepted.path}?requestId=does-not-exist',
    ));
    await tester.pumpAndSettle();

    expect(find.text('This request could not be found.'), findsOneWidget);
    expect(find.text('A doctor accepted your request'), findsNothing);
  });
}