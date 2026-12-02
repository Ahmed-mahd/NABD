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
