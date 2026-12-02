// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name shown in the system task switcher.
  ///
  /// In en, this message translates to:
  /// **'NABD'**
  String get appName;

  /// Shown on screens that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Under construction'**
  String get underConstruction;

  /// Tooltip of the button that switches between Arabic and English.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguage;

  /// Label showing a screen's number from the task distribution.
  ///
  /// In en, this message translates to:
  /// **'Screen {number}'**
  String screenNumber(int number);

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Finding a doctor'**
  String get searchTitle;

  /// No description provided for @searchConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get searchConnecting;

  /// No description provided for @searchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for an available doctor'**
  String get searchSearching;

  /// No description provided for @searchRequestSent.
  ///
  /// In en, this message translates to:
  /// **'A doctor is reviewing your request'**
  String get searchRequestSent;

  /// No description provided for @searchStayOnScreen.
  ///
  /// In en, this message translates to:
  /// **'Please stay on this screen.'**
  String get searchStayOnScreen;

  /// No description provided for @cancelSearch.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelSearch;

  /// No description provided for @cancelSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the doctor request?'**
  String get cancelSearchTitle;

  /// No description provided for @cancelSearchBody.
  ///
  /// In en, this message translates to:
  /// **'You will not be connected to a doctor if you cancel.'**
  String get cancelSearchBody;

  /// No description provided for @cancelSearchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get cancelSearchConfirm;

  /// No description provided for @keepSearching.
  ///
  /// In en, this message translates to:
  /// **'Keep searching'**
  String get keepSearching;

  /// No description provided for @noDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'No doctor is available right now'**
  String get noDoctorTitle;

  /// SAFETY-CRITICAL wording. Must be approved by the clinical reviewer.
  ///
  /// In en, this message translates to:
  /// **'If this is an emergency, call an ambulance now or go to the nearest hospital.'**
  String get noDoctorBody;

  /// No description provided for @nearbyHospitals.
  ///
  /// In en, this message translates to:
  /// **'Nearby hospitals'**
  String get nearbyHospitals;

  /// No description provided for @acceptedAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor found'**
  String get acceptedAppBarTitle;

  /// No description provided for @acceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'A doctor accepted your request'**
  String get acceptedTitle;

  /// No description provided for @acceptedYourDoctor.
  ///
  /// In en, this message translates to:
  /// **'Your doctor'**
  String get acceptedYourDoctor;

  /// No description provided for @acceptedNextStep.
  ///
  /// In en, this message translates to:
  /// **'The doctor will see you on a video call. Find a quiet place with a good internet connection.'**
  String get acceptedNextStep;

  /// No description provided for @startVideoConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start video consultation'**
  String get startVideoConsultation;

  /// No description provided for @requestNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request could not be found.'**
  String get requestNotFound;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @confirmAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get confirmAppBarTitle;

  /// No description provided for @confirmQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is this a life-threatening emergency?'**
  String get confirmQuestion;

  /// SAFETY-CRITICAL: this title and the dangerSign* list must be approved by the clinical reviewer.
  ///
  /// In en, this message translates to:
  /// **'Call an ambulance immediately if the person:'**
  String get dangerSignsTitle;

  /// No description provided for @dangerSignUnconscious.
  ///
  /// In en, this message translates to:
  /// **'is unconscious or not responding'**
  String get dangerSignUnconscious;

  /// No description provided for @dangerSignBreathing.
  ///
  /// In en, this message translates to:
  /// **'is not breathing or is struggling to breathe'**
  String get dangerSignBreathing;

  /// No description provided for @dangerSignChestPain.
  ///
  /// In en, this message translates to:
  /// **'has severe chest pain'**
  String get dangerSignChestPain;

  /// No description provided for @dangerSignBleeding.
  ///
  /// In en, this message translates to:
  /// **'is bleeding heavily'**
  String get dangerSignBleeding;

  /// No description provided for @dangerSignStroke.
  ///
  /// In en, this message translates to:
  /// **'has sudden face drooping, arm weakness or slurred speech'**
  String get dangerSignStroke;

  /// No description provided for @confirmOtherwise.
  ///
  /// In en, this message translates to:
  /// **'If not, describe how you feel to the NABD assistant. It will help connect you with a doctor.'**
  String get confirmOtherwise;

  /// No description provided for @talkToAssistant.
  ///
  /// In en, this message translates to:
  /// **'Talk to the NABD assistant'**
  String get talkToAssistant;

  /// No description provided for @assistantDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The assistant does not diagnose. If in doubt, call 123.'**
  String get assistantDisclaimer;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome to NABD'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How can we help you today?'**
  String get homeSubtitle;

  /// No description provided for @homeEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'I need medical help now'**
  String get homeEmergencyTitle;

  /// No description provided for @homeEmergencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get connected to a doctor, or call an ambulance'**
  String get homeEmergencySubtitle;

  /// No description provided for @homeKeychainTitle.
  ///
  /// In en, this message translates to:
  /// **'NABD keychain'**
  String get homeKeychainTitle;

  /// No description provided for @homeKeychainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your device to share heart rate, oxygen and temperature'**
  String get homeKeychainSubtitle;

  /// No description provided for @homeServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get homeServicesTitle;

  /// No description provided for @navDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get navDoctors;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navMedicalRecords.
  ///
  /// In en, this message translates to:
  /// **'Medical records'**
  String get navMedicalRecords;

  /// No description provided for @navPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get navPrescriptions;

  /// No description provided for @navNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby hospitals and pharmacies'**
  String get navNearby;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile and settings'**
  String get navProfile;

  /// No description provided for @keychainPairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect keychain'**
  String get keychainPairingTitle;

  /// No description provided for @keychainPairingIntro.
  ///
  /// In en, this message translates to:
  /// **'Turn on your NABD keychain and keep it close to your phone.'**
  String get keychainPairingIntro;

  /// No description provided for @keychainSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for nearby devices…'**
  String get keychainSearching;

  /// No description provided for @keychainNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No keychain found. Make sure it is turned on and close to your phone.'**
  String get keychainNoneFound;

  /// No description provided for @keychainSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get keychainSearchAgain;

  /// No description provided for @keychainConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get keychainConnect;

  /// No description provided for @keychainConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the keychain. Please try again.'**
  String get keychainConnectFailed;

  /// SAFETY-CRITICAL: must be shown with every keychain reading. Wording to be approved by the clinical reviewer.
  ///
  /// In en, this message translates to:
  /// **'The NABD keychain is a prototype, not a certified medical device. Its readings are for information only and do not replace a doctor\'s examination.'**
  String get keychainPrototypeNote;

  /// No description provided for @keychainStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Keychain and vital signs'**
  String get keychainStatusTitle;

  /// No description provided for @keychainConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get keychainConnected;

  /// No description provided for @keychainNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Keychain not connected'**
  String get keychainNotConnected;

  /// No description provided for @keychainConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect keychain'**
  String get keychainConnectAction;

  /// No description provided for @keychainDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get keychainDisconnect;

  /// No description provided for @vitalHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get vitalHeartRate;

  /// No description provided for @vitalOxygen.
  ///
  /// In en, this message translates to:
  /// **'Blood oxygen (SpO₂)'**
  String get vitalOxygen;

  /// No description provided for @vitalTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get vitalTemperature;

  /// No description provided for @vitalNoContact.
  ///
  /// In en, this message translates to:
  /// **'Sensor not touching the skin'**
  String get vitalNoContact;

  /// No description provided for @vitalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get vitalUnavailable;

  /// No description provided for @vitalWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for readings…'**
  String get vitalWaiting;

  /// When the latest keychain reading was taken.
  ///
  /// In en, this message translates to:
  /// **'Updated at {time}'**
  String vitalsUpdatedAt(String time);

  /// Unit for heart rate: beats per minute.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get unitBpm;

  /// Emergency button. 123 is Egypt's ambulance number; keep the number in every language.
  ///
  /// In en, this message translates to:
  /// **'Call ambulance 123'**
  String get callAmbulance;

  /// No description provided for @dialerUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone app'**
  String get dialerUnavailableTitle;

  /// No description provided for @dialerUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Please call the ambulance yourself on this number:'**
  String get dialerUnavailableBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
