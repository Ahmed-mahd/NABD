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
}
