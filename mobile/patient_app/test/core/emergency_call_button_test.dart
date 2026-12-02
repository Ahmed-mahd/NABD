import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_patient/core/services/phone_dialer.dart';
import 'package:nabd_patient/core/widgets/emergency_call_button.dart';
import 'package:nabd_patient/l10n/l10n.dart';

/// Records which numbers were dialled instead of opening a real dialer.
class _FakeDialer implements PhoneDialer {
  _FakeDialer({required this.succeeds});

  final bool succeeds;
  final List<String> dialled = [];

  @override
  Future<bool> openDialer(String phoneNumber) async {
    dialled.add(phoneNumber);
    return succeeds;
  }
}

Widget _app(PhoneDialer dialer) {
  return ProviderScope(
    overrides: [phoneDialerProvider.overrideWithValue(dialer)],
    child: const MaterialApp(
      locale: Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: Center(child: EmergencyCallButton())),
    ),
  );
}

void main() {
  testWidgets('tapping the button opens the dialer with 123', (tester) async {
    final dialer = _FakeDialer(succeeds: true);
    await tester.pumpWidget(_app(dialer));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Call ambulance 123'));
    await tester.pumpAndSettle();

    expect(dialer.dialled, ['123']);
    expect(find.text("Couldn't open the phone app"), findsNothing);
  });

  testWidgets('if the dialer cannot open, the number is shown instead',
      (tester) async {
    final dialer = _FakeDialer(succeeds: false);
    await tester.pumpWidget(_app(dialer));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Call ambulance 123'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't open the phone app"), findsOneWidget);
    expect(find.text('123'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't open the phone app"), findsNothing);
  });
}