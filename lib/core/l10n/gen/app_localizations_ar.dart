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
  String get loginHint =>
      'استخدم البريد الإلكتروني وكلمة المرور اللذين زودتك بهما الروضة.';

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
  String get childStatusNotMarked => 'لم يُحدّد';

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
  String get lastUpdated => 'لم تتم المزامنة بعد';

  @override
  String dataUpdatedAt(String time) {
    return 'تم التحديث في $time';
  }

  @override
  String get dataUpdatedJustNow => 'تم التحديث الآن';

  @override
  String dataUpdatedMinutesAgo(int minutes) {
    return 'تم التحديث قبل $minutes دقيقة';
  }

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
  String get errorEmailNotRegistered =>
      'هذا البريد الإلكتروني غير مسجل لدى الروضة.';

  @override
  String get errorAccountInactive =>
      'هذا الحساب أو الروضة غير نشط. يرجى التواصل مع الروضة.';

  @override
  String get errorRateLimited => 'محاولات كثيرة. يرجى إعادة المحاولة بعد قليل.';

  @override
  String get errorInvalidCode =>
      'هذا الرمز غير صالح أو انتهت صلاحيته. اطلب رمزاً جديداً.';

  @override
  String homeArrivalTime(String time) {
    return 'وصل الساعة $time';
  }

  @override
  String homeDepartureTime(String time) {
    return 'غادر الساعة $time';
  }

  @override
  String homeDepartureBy(String time, String name) {
    return 'غادر الساعة $time · استلمه $name';
  }

  @override
  String homeMeal(String meal) {
    return 'الوجبة: $meal';
  }

  @override
  String get previousWeek => 'الأسبوع السابق';

  @override
  String get nextWeek => 'الأسبوع التالي';

  @override
  String get today => 'اليوم';

  @override
  String get mealBreakfast => 'الفطور';

  @override
  String get mealLunch => 'الغداء';

  @override
  String get mealDinner => 'العشاء';

  @override
  String get mealAte => 'أكل';

  @override
  String get mealDidNotEat => 'لم يأكل';

  @override
  String get mealNotRecorded => 'لم يُسجّل';

  @override
  String get noMealsEnabled => 'لا توجد وجبات مفعّلة.';

  @override
  String get noActivities => 'لا توجد أنشطة مجدولة.';

  @override
  String get now => 'الآن';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'الفرنسية';

  @override
  String get settingsPhoneNumber => 'رقم الهاتف';

  @override
  String get settingsEmail => 'البريد الإلكتروني';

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
