// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'كيديي';

  @override
  String get welcomeTitle => 'يومُ طفلك، بين يديك';

  @override
  String get welcomeSubtitle =>
      'الحضور والاستلام والوجبات وجدول الأنشطة من روضتك، لحظة بلحظة.';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get exploreDemo => 'استكشف التطبيق (نسخة تجريبية)';

  @override
  String get freeForParents => 'مجاني للأولياء. روضتك هي من تمنحك الوصول.';

  @override
  String get loginTitle => 'مرحباً بعودتك';

  @override
  String get loginHint => 'سجّل الدخول ببريدك الإلكتروني وكلمة المرور.';

  @override
  String get signupTitle => 'إنشاء حسابك';

  @override
  String get signupHint =>
      'استخدم البريد الإلكتروني الذي سجّلته لك الروضة، ثم اختر كلمة مرور.';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get createAccountButton => 'إنشاء الحساب';

  @override
  String get consent =>
      'أوافق على الشروط وإشعار الخصوصية، بما في ذلك طريقة التعامل مع بيانات طفلي.';

  @override
  String get codeTitle => 'تحقّق من بريدك';

  @override
  String codeSent(String email) {
    return 'أرسلنا رمزاً من 6 أرقام إلى $email';
  }

  @override
  String get verify => 'تحقّق';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get changeEmail => 'تغيير البريد';

  @override
  String get spamHint => 'لم يصلك؟ تحقّق من البريد المزعج.';

  @override
  String get callKindergarten => 'اتصل بالروضة';

  @override
  String get kindergartenPhoneUnavailable => 'رقم هاتف الروضة غير متوفر بعد.';

  @override
  String get kindergartenName => 'روضة الملائكة الصغار';

  @override
  String get homeDate => 'الأربعاء 4 نوفمبر';

  @override
  String get chooseChildTitle => 'من تريد أن تشاهد؟';

  @override
  String get childStatusPresent => 'حاضر';

  @override
  String get childStatusNotArrived => 'لم يصل بعد';

  @override
  String get childStatusAbsent => 'غائب';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabAlerts => 'التنبيهات';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get alertsToday => 'اليوم';

  @override
  String get alertsYesterday => 'أمس';

  @override
  String get alertsEarlier => 'أقدم';

  @override
  String get alertsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get alertsEmpty => 'لا توجد تنبيهات حالياً.';

  @override
  String alertArrival(String child, String time) {
    return 'وصل $child الساعة $time';
  }

  @override
  String alertPickupFatima(String child, String time) {
    return 'استلمت فاطمة $child الساعة $time';
  }

  @override
  String alertPickupKarim(String child, String time) {
    return 'استلم كريم $child الساعة $time';
  }

  @override
  String alertMarkedAbsent(String child) {
    return 'سُجّل $child غائباً اليوم';
  }

  @override
  String get alertMonday => 'الاثنين';

  @override
  String get attendance => 'الحضور';

  @override
  String get attendancePresent => 'حاضر';

  @override
  String get attendanceUnavailable => 'معلومات الحضور غير متاحة';

  @override
  String get arrivalTime => 'الساعة 08:15';

  @override
  String get attendanceSummary => '14 يوم حضور هذا الشهر';

  @override
  String get meals => 'الوجبات';

  @override
  String get mealDetails => 'اليوم: كسكس بالخضار';

  @override
  String get timetable => 'الجدول';

  @override
  String get nextActivity => 'التالي: الرسم 10:00';

  @override
  String get foodRestrictions => 'القيود الغذائية';

  @override
  String get restrictionDetails => 'الفول السوداني، الحليب';

  @override
  String get lastUpdated => 'آخر تحديث 10:32';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get errorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get errorOffline => 'لا يوجد اتصال. حاول مرة أخرى.';

  @override
  String get errorWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get errorPasswordShort => '8 أحرف على الأقل.';

  @override
  String get errorEmail => 'بريد إلكتروني غير صالح.';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'الفرنسية';

  @override
  String get settingsPhoneNumber => 'رقم الهاتف';

  @override
  String get settingsChildren => 'أطفالي';

  @override
  String get settingsPhoneChangeHint => 'لتغيير رقمك، تواصل مع الروضة.';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsEnabled => 'مفعّلة';

  @override
  String get notificationsDisabled => 'غير مفعّلة';

  @override
  String appVersion(String version) {
    return 'كيديي · الإصدار $version';
  }

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get notificationsOff =>
      'الإشعارات متوقفة. لن يصلك تنبيه عند وصول طفلك.';

  @override
  String get turnOn => 'تفعيل';

  @override
  String get soon => 'شاشة تُبنى حسب المواصفات.';

  @override
  String get benefit1 => 'حالة الحضور والاستلام مباشرةً';

  @override
  String get benefit2 => 'وجبات الأسبوع وجدول الأنشطة';

  @override
  String get benefit3 => 'تنبيهات على هاتفك';
}
