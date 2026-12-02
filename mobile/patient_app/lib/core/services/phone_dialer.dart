import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialer with a number already typed in.
///
/// The patient still presses "call" themselves: the app never places calls,
/// so it needs no CALL_PHONE permission (least privilege).
abstract interface class PhoneDialer {
  /// Returns false if no dialer app could be opened.
  Future<bool> openDialer(String phoneNumber);
}

/// Real implementation using the url_launcher plugin.
class UrlLauncherPhoneDialer implements PhoneDialer {
  const UrlLauncherPhoneDialer();

  @override
  Future<bool> openDialer(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      return await launchUrl(uri);
    } on Exception {
      // Never let a launch failure crash an emergency screen.
      return false;
    }
  }
}

final phoneDialerProvider = Provider<PhoneDialer>(
  (ref) => const UrlLauncherPhoneDialer(),
);