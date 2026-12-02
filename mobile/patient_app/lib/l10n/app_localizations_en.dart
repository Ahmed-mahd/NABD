// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NABD';

  @override
  String get underConstruction => 'Under construction';

  @override
  String get switchLanguage => 'Switch language';

  @override
  String screenNumber(int number) {
    return 'Screen $number';
  }

  @override
  String get searchTitle => 'Finding a doctor';

  @override
  String get searchConnecting => 'Connecting…';

  @override
  String get searchSearching => 'Searching for an available doctor';

  @override
  String get searchRequestSent => 'A doctor is reviewing your request';

  @override
  String get searchStayOnScreen => 'Please stay on this screen.';

  @override
  String get cancelSearch => 'Cancel request';

  @override
  String get cancelSearchTitle => 'Cancel the doctor request?';

  @override
  String get cancelSearchBody =>
      'You will not be connected to a doctor if you cancel.';

  @override
  String get cancelSearchConfirm => 'Yes, cancel';

  @override
  String get keepSearching => 'Keep searching';

  @override
  String get noDoctorTitle => 'No doctor is available right now';

  @override
  String get noDoctorBody =>
      'If this is an emergency, call an ambulance now or go to the nearest hospital.';

  @override
  String get nearbyHospitals => 'Nearby hospitals';

  @override
  String get acceptedAppBarTitle => 'Doctor found';

  @override
  String get acceptedTitle => 'A doctor accepted your request';

  @override
  String get acceptedYourDoctor => 'Your doctor';

  @override
  String get acceptedNextStep =>
      'The doctor will see you on a video call. Find a quiet place with a good internet connection.';

  @override
  String get startVideoConsultation => 'Start video consultation';

  @override
  String get requestNotFound => 'This request could not be found.';

  @override
  String get backToHome => 'Back to home';

  @override
  String get confirmAppBarTitle => 'Emergency';

  @override
  String get confirmQuestion => 'Is this a life-threatening emergency?';

  @override
  String get dangerSignsTitle => 'Call an ambulance immediately if the person:';

  @override
  String get dangerSignUnconscious => 'is unconscious or not responding';

  @override
  String get dangerSignBreathing =>
      'is not breathing or is struggling to breathe';

  @override
  String get dangerSignChestPain => 'has severe chest pain';

  @override
  String get dangerSignBleeding => 'is bleeding heavily';

  @override
  String get dangerSignStroke =>
      'has sudden face drooping, arm weakness or slurred speech';

  @override
  String get confirmOtherwise =>
      'If not, describe how you feel to the NABD assistant. It will help connect you with a doctor.';

  @override
  String get talkToAssistant => 'Talk to the NABD assistant';

  @override
  String get assistantDisclaimer =>
      'The assistant does not diagnose. If in doubt, call 123.';

  @override
  String get notNow => 'Not now';

  @override
  String get homeGreeting => 'Welcome to NABD';

  @override
  String get homeSubtitle => 'How can we help you today?';

  @override
  String get homeEmergencyTitle => 'I need medical help now';

  @override
  String get homeEmergencySubtitle =>
      'Get connected to a doctor, or call an ambulance';

  @override
  String get homeKeychainTitle => 'NABD keychain';

  @override
  String get homeKeychainSubtitle =>
      'Connect your device to share heart rate, oxygen and temperature';

  @override
  String get homeServicesTitle => 'Services';

  @override
  String get navDoctors => 'Doctors';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navMedicalRecords => 'Medical records';

  @override
  String get navPrescriptions => 'Prescriptions';

  @override
  String get navNearby => 'Nearby hospitals and pharmacies';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile and settings';

  @override
  String get keychainPairingTitle => 'Connect keychain';

  @override
  String get keychainPairingIntro =>
      'Turn on your NABD keychain and keep it close to your phone.';

  @override
  String get keychainSearching => 'Searching for nearby devices…';

  @override
  String get keychainNoneFound =>
      'No keychain found. Make sure it is turned on and close to your phone.';

  @override
  String get keychainSearchAgain => 'Search again';

  @override
  String get keychainConnect => 'Connect';

  @override
  String get keychainConnectFailed =>
      'Couldn\'t connect to the keychain. Please try again.';

  @override
  String get keychainPrototypeNote =>
      'The NABD keychain is a prototype, not a certified medical device. Its readings are for information only and do not replace a doctor\'s examination.';

  @override
  String get keychainStatusTitle => 'Keychain and vital signs';

  @override
  String get keychainConnected => 'Connected';

  @override
  String get keychainNotConnected => 'Keychain not connected';

  @override
  String get keychainConnectAction => 'Connect keychain';

  @override
  String get keychainDisconnect => 'Disconnect';

  @override
  String get vitalHeartRate => 'Heart rate';

  @override
  String get vitalOxygen => 'Blood oxygen (SpO₂)';

  @override
  String get vitalTemperature => 'Temperature';

  @override
  String get vitalNoContact => 'Sensor not touching the skin';

  @override
  String get vitalUnavailable => 'Not available';

  @override
  String get vitalWaiting => 'Waiting for readings…';

  @override
  String vitalsUpdatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get unitBpm => 'bpm';

  @override
  String get callAmbulance => 'Call ambulance 123';

  @override
  String get dialerUnavailableTitle => 'Couldn\'t open the phone app';

  @override
  String get dialerUnavailableBody =>
      'Please call the ambulance yourself on this number:';

  @override
  String get ok => 'OK';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';
}
