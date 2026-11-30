// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'نبض';

  @override
  String get underConstruction => 'قيد التطوير';

  @override
  String get switchLanguage => 'تغيير اللغة';

  @override
  String screenNumber(int number) {
    return 'شاشة رقم $number';
  }
}
