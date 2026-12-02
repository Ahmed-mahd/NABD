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

  @override
  String get searchTitle => 'البحث عن طبيب';

  @override
  String get searchConnecting => 'جارٍ الاتصال…';

  @override
  String get searchSearching => 'نبحث عن طبيب متاح';

  @override
  String get searchRequestSent => 'طبيب يراجع طلبك الآن';

  @override
  String get searchStayOnScreen => 'يُرجى البقاء على هذه الشاشة.';

  @override
  String get cancelSearch => 'إلغاء الطلب';

  @override
  String get cancelSearchTitle => 'إلغاء طلب الطبيب؟';

  @override
  String get cancelSearchBody => 'لن يتم توصيلك بطبيب إذا ألغيت الطلب.';

  @override
  String get cancelSearchConfirm => 'نعم، إلغاء';

  @override
  String get keepSearching => 'متابعة البحث';

  @override
  String get noDoctorTitle => 'لا يوجد طبيب متاح الآن';

  @override
  String get noDoctorBody =>
      'إذا كانت حالتك طارئة، اتصل بالإسعاف الآن أو توجّه إلى أقرب مستشفى.';

  @override
  String get nearbyHospitals => 'أقرب المستشفيات';

  @override
  String get callAmbulance => 'اتصل بالإسعاف 123';

  @override
  String get dialerUnavailableTitle => 'تعذّر فتح تطبيق الهاتف';

  @override
  String get dialerUnavailableBody =>
      'يُرجى الاتصال بالإسعاف بنفسك على هذا الرقم:';

  @override
  String get ok => 'حسنًا';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get tryAgain => 'حاول مرة أخرى';
}
