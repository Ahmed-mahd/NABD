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
  String get acceptedAppBarTitle => 'تم العثور على طبيب';

  @override
  String get acceptedTitle => 'وافق طبيب على طلبك';

  @override
  String get acceptedYourDoctor => 'طبيبك';

  @override
  String get acceptedNextStep =>
      'سيقابلك الطبيب في مكالمة فيديو. اختر مكانًا هادئًا واتصالًا جيدًا بالإنترنت.';

  @override
  String get startVideoConsultation => 'بدء الاستشارة بالفيديو';

  @override
  String get requestNotFound => 'تعذّر العثور على هذا الطلب.';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get confirmAppBarTitle => 'طوارئ';

  @override
  String get confirmQuestion => 'هل هذه حالة طارئة تهدد الحياة؟';

  @override
  String get dangerSignsTitle => 'اتصل بالإسعاف فورًا إذا كان الشخص:';

  @override
  String get dangerSignUnconscious => 'فاقدًا للوعي أو لا يستجيب';

  @override
  String get dangerSignBreathing => 'لا يتنفس أو يتنفس بصعوبة شديدة';

  @override
  String get dangerSignChestPain => 'يعاني من ألم شديد في الصدر';

  @override
  String get dangerSignBleeding => 'ينزف بشدة';

  @override
  String get dangerSignStroke =>
      'يعاني فجأة من ارتخاء في الوجه أو ضعف في الذراع أو صعوبة في الكلام';

  @override
  String get confirmOtherwise =>
      'إن لم يكن كذلك، صِف ما تشعر به لمساعد نبض، وسيساعدك في التواصل مع طبيب.';

  @override
  String get talkToAssistant => 'تحدّث مع مساعد نبض';

  @override
  String get assistantDisclaimer =>
      'المساعد لا يشخّص الحالات. إذا كنت في شك، اتصل بـ 123.';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get homeGreeting => 'أهلًا بك في نبض';

  @override
  String get homeSubtitle => 'كيف يمكننا مساعدتك اليوم؟';

  @override
  String get homeEmergencyTitle => 'أحتاج مساعدة طبية الآن';

  @override
  String get homeEmergencySubtitle => 'تواصل مع طبيب أو اتصل بالإسعاف';

  @override
  String get homeKeychainTitle => 'جهاز نبض';

  @override
  String get homeKeychainSubtitle =>
      'اربط جهازك لمشاركة نبض القلب والأكسجين ودرجة الحرارة';

  @override
  String get homeServicesTitle => 'الخدمات';

  @override
  String get navDoctors => 'الأطباء';

  @override
  String get navAppointments => 'المواعيد';

  @override
  String get navMedicalRecords => 'السجلات الطبية';

  @override
  String get navPrescriptions => 'الوصفات الطبية';

  @override
  String get navNearby => 'المستشفيات والصيدليات القريبة';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navProfile => 'الملف الشخصي والإعدادات';

  @override
  String get keychainPairingTitle => 'ربط جهاز نبض';

  @override
  String get keychainPairingIntro => 'شغّل جهاز نبض وضعه بالقرب من هاتفك.';

  @override
  String get keychainSearching => 'جارٍ البحث عن الأجهزة القريبة…';

  @override
  String get keychainNoneFound =>
      'لم يتم العثور على أي جهاز. تأكد من تشغيله وقربه من هاتفك.';

  @override
  String get keychainSearchAgain => 'البحث مرة أخرى';

  @override
  String get keychainConnect => 'ربط';

  @override
  String get keychainConnectFailed =>
      'تعذّر الاتصال بالجهاز. يُرجى المحاولة مرة أخرى.';

  @override
  String get keychainPrototypeNote =>
      'جهاز نبض نموذج أولي وليس جهازًا طبيًا معتمدًا. قراءاته للاطلاع فقط ولا تُغني عن فحص الطبيب.';

  @override
  String get keychainStatusTitle => 'الجهاز والعلامات الحيوية';

  @override
  String get keychainConnected => 'متصل';

  @override
  String get keychainNotConnected => 'الجهاز غير متصل';

  @override
  String get keychainConnectAction => 'ربط الجهاز';

  @override
  String get keychainDisconnect => 'قطع الاتصال';

  @override
  String get vitalHeartRate => 'نبض القلب';

  @override
  String get vitalOxygen => 'نسبة الأكسجين في الدم';

  @override
  String get vitalTemperature => 'درجة الحرارة';

  @override
  String get vitalNoContact => 'الحساس لا يلامس الجلد';

  @override
  String get vitalUnavailable => 'غير متوفر';

  @override
  String get vitalWaiting => 'في انتظار القراءات…';

  @override
  String vitalsUpdatedAt(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String get unitBpm => 'نبضة/دقيقة';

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
