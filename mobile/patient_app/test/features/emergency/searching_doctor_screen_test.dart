import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/core/routing/app_routes.dart';
import 'package:nabd_patient/features/emergency/data/emergency_repository_provider.dart';
import 'package:nabd_patient/features/emergency/data/mock_emergency_repository.dart';
import 'package:nabd_patient/features/emergency/domain/emergency_repository.dart';
import 'package:nabd_patient/features/emergency/domain/emergency_request.dart';
import 'package:nabd_patient/features/emergency/presentation/searching_doctor_screen.dart';
import 'package:nabd_patient/l10n/l10n.dart';

const _step = Duration(milliseconds: 100);

/// Builds screen 12 with a chosen repository and simple stand-in screens
/// for the places it navigates to.
Widget _app(EmergencyRepository repository) {
  final router = GoRouter(
    initialLocation: AppScreen.searchingDoctor.path,
    routes: [
      GoRoute(
        path: AppScreen.searchingDoctor.path,
        builder: (_, _) => const SearchingDoctorScreen(caseId: 'test-case'),
      ),
      GoRoute(
        path: AppScreen.doctorAccepted.path,
        builder: (_, state) => Scaffold(
          body: Text('ACCEPTED ${state.uri.queryParameters['requestId']}'),
        ),
      ),
      GoRoute(
        path: AppScreen.home.path,
        builder: (_, _) => const Scaffold(body: Text('HOME SCREEN')),
      ),
      GoRoute(
        path: AppScreen.nearbyServices.path,
        builder: (_, _) => const Scaffold(body: Text('NEARBY SCREEN')),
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

/// Moves fake time forward, then lets streams and rebuilds settle.
/// (pumpAndSettle can't be used: the spinner animates forever.)
Future<void> _advance(WidgetTester tester, [Duration by = _step]) async {
  await tester.pump(by);
  await tester.pump();
  await tester.pump();
}

/// A repository that always fails, to test the error state.
class _FailingRepository implements EmergencyRepository {
  @override
  Future<String> createRequest({required String caseId}) async =>
      throw Exception('network down');

  @override
  Stream<EmergencyRequest> watchRequest(String requestId) => const Stream.empty();

  @override
  Future<void> cancelRequest(String requestId) async {}
}

void main() {
  testWidgets('shows live progress, then opens Doctor Accepted', (tester) async {
    await tester.pumpWidget(_app(MockEmergencyRepository(stepDelay: _step)));
    await _advance(tester, Duration.zero);

    expect(find.text('Searching for an available doctor'), findsOneWidget);
    expect(find.text('Call ambulance 123'), findsOneWidget);

    await _advance(tester);
    expect(find.text('A doctor is reviewing your request'), findsOneWidget);

    await _advance(tester);
    await _advance(tester, const Duration(milliseconds: 500)); // page transition
    expect(find.text('ACCEPTED mock-request-1'), findsOneWidget);
  });

  testWidgets('when no doctor accepts, shows hospitals and 123', (tester) async {
    await tester.pumpWidget(
      _app(MockEmergencyRepository(stepDelay: _step, outcome: MockOutcome.timedOut)),
    );
    await _advance(tester, Duration.zero);
    await _advance(tester);
    await _advance(tester);

    expect(find.text('No doctor is available right now'), findsOneWidget);
    expect(find.text('Nearby hospitals'), findsOneWidget);
    expect(find.text('Call ambulance 123'), findsOneWidget);
  });

  testWidgets('cancel asks for confirmation, then returns home', (tester) async {
    // Slow steps so the doctor can't "accept" while we're cancelling.
    await tester.pumpWidget(
      _app(MockEmergencyRepository(stepDelay: const Duration(seconds: 5))),
    );
    await _advance(tester, Duration.zero);

    await tester.tap(find.text('Cancel request'));
    await _advance(tester, const Duration(milliseconds: 300)); // dialog opens
    expect(find.text('Cancel the doctor request?'), findsOneWidget);

    await tester.tap(find.text('Yes, cancel'));
    await _advance(tester, const Duration(milliseconds: 500));
    expect(find.text('HOME SCREEN'), findsOneWidget);

    // Let the mock's remaining timers run out so the test ends cleanly.
    await _advance(tester, const Duration(seconds: 10));
  });

  testWidgets('a failure shows an error, keeps 123, and does not auto-retry',
      (tester) async {
    await tester.pumpWidget(_app(_FailingRepository()));
    await _advance(tester, Duration.zero);
    await _advance(tester, const Duration(seconds: 5));

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Call ambulance 123'), findsOneWidget);
  });
}