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

  /// The name of the application
  ///
  /// In ar, this message translates to:
  /// **'طلباتك'**
  String get appName;

  /// App tagline shown on splash and onboarding
  ///
  /// In ar, this message translates to:
  /// **'اطلب الآن... نوصلك أسرع'**
  String get appTagline;

  /// Secondary tagline
  ///
  /// In ar, this message translates to:
  /// **'كل ما تحتاجه... يصل إليك'**
  String get appTaglineSecondary;

  /// Generic loading text
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get loading;

  /// Retry button label
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// Cancel button label
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// Confirm button label
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// Save button label
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// Delete button label
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// Edit button label
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// Done button label
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// Next button label
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// Back button label
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// Skip button label
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// Yes label
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No label
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// Or divider
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get or;

  /// Optional field label
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get optional;

  /// Required field label
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get required;

  /// Generic unknown error message
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. يرجى المحاولة مجدداً.'**
  String get unknownError;

  /// Network connectivity error
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك.'**
  String get networkError;

  /// Empty state title
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResultsFound;

  /// Pull to refresh hint
  ///
  /// In ar, this message translates to:
  /// **'اسحب للتحديث'**
  String get pullToRefresh;

  /// First onboarding screen title
  ///
  /// In ar, this message translates to:
  /// **'توصيل سريع'**
  String get onboardingTitle1;

  /// First onboarding screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'احصل على طلبك في أقل من 30 دقيقة مباشرة إلى بابك'**
  String get onboardingSubtitle1;

  /// Second onboarding screen title
  ///
  /// In ar, this message translates to:
  /// **'آمن وموثوق'**
  String get onboardingTitle2;

  /// Second onboarding screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'تتبع طلبك لحظة بلحظة مع ضمان الأمان الكامل'**
  String get onboardingSubtitle2;

  /// Third onboarding screen title
  ///
  /// In ar, this message translates to:
  /// **'دعم 24/7'**
  String get onboardingTitle3;

  /// Third onboarding screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'فريق دعم متاح على مدار الساعة لخدمتك في أي وقت'**
  String get onboardingSubtitle3;

  /// Get started CTA on last onboarding screen
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get getStarted;

  /// Login screen title
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك'**
  String get loginTitle;

  /// Login screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك للمتابعة'**
  String get loginSubtitle;

  /// Phone number field label
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// Phone number field hint
  ///
  /// In ar, this message translates to:
  /// **'01XXXXXXXXX'**
  String get phoneNumberHint;

  /// Send OTP button label
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التحقق'**
  String get sendOtp;

  /// Google sign-in button label
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بحساب Google'**
  String get continueWithGoogle;

  /// Terms and privacy consent text
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة، أنت توافق على شروط الاستخدام وسياسة الخصوصية'**
  String get termsAndPrivacy;

  /// OTP screen title
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get otpTitle;

  /// OTP screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمز مكون من 6 أرقام إلى'**
  String get otpSubtitle;

  /// OTP resend countdown label
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال خلال'**
  String get otpResendIn;

  /// OTP resend button label
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get otpResend;

  /// OTP verify button label
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get otpVerify;

  /// OTP invalid error
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غير صحيح'**
  String get otpInvalid;

  /// OTP expired error
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الرمز. يرجى طلب رمز جديد.'**
  String get otpExpired;

  /// Profile completion screen title
  ///
  /// In ar, this message translates to:
  /// **'أكمل ملفك الشخصي'**
  String get profileCompletionTitle;

  /// Profile completion screen subtitle
  ///
  /// In ar, this message translates to:
  /// **'أخبرنا عن نفسك لإكمال إنشاء حسابك'**
  String get profileCompletionSubtitle;

  /// Full name field label
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// Full name field hint
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمك الكامل'**
  String get fullNameHint;

  /// Email field label
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailAddress;

  /// Email field hint
  ///
  /// In ar, this message translates to:
  /// **'example@email.com'**
  String get emailAddressHint;

  /// Add photo button
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addPhoto;

  /// Change photo button
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changePhoto;

  /// Complete profile button
  ///
  /// In ar, this message translates to:
  /// **'إكمال الملف الشخصي'**
  String get completeProfile;

  /// Sign out button label
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// Sign out confirmation dialog title
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج؟'**
  String get signOutConfirm;

  /// Bottom nav home label
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// Bottom nav orders label
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get navOrders;

  /// Bottom nav addresses label
  ///
  /// In ar, this message translates to:
  /// **'عناويني'**
  String get navAddresses;

  /// Bottom nav profile label
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navProfile;

  /// Addresses screen title
  ///
  /// In ar, this message translates to:
  /// **'عناويني'**
  String get addressesTitle;

  /// Add address button
  ///
  /// In ar, this message translates to:
  /// **'إضافة عنوان'**
  String get addAddress;

  /// Edit address screen title
  ///
  /// In ar, this message translates to:
  /// **'تعديل العنوان'**
  String get editAddress;

  /// Delete address button
  ///
  /// In ar, this message translates to:
  /// **'حذف العنوان'**
  String get deleteAddress;

  /// Delete address confirmation
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف هذا العنوان؟'**
  String get deleteAddressConfirm;

  /// Set as default address button
  ///
  /// In ar, this message translates to:
  /// **'تعيين كعنوان افتراضي'**
  String get setAsDefault;

  /// Default address badge label
  ///
  /// In ar, this message translates to:
  /// **'العنوان الافتراضي'**
  String get defaultAddress;

  /// Address label field
  ///
  /// In ar, this message translates to:
  /// **'تسمية العنوان'**
  String get addressLabel;

  /// Address label hint
  ///
  /// In ar, this message translates to:
  /// **'البيت، العمل، أخرى...'**
  String get addressLabelHint;

  /// Address line field label
  ///
  /// In ar, this message translates to:
  /// **'العنوان التفصيلي'**
  String get addressLine;

  /// Address line field hint
  ///
  /// In ar, this message translates to:
  /// **'الشارع، المبنى، الدور...'**
  String get addressLineHint;

  /// Pick on map button
  ///
  /// In ar, this message translates to:
  /// **'اختر على الخريطة'**
  String get pickOnMap;

  /// Current location button
  ///
  /// In ar, this message translates to:
  /// **'موقعي الحالي'**
  String get currentLocation;

  /// Map picker screen title
  ///
  /// In ar, this message translates to:
  /// **'حدد موقعك'**
  String get mapPickerTitle;

  /// Map picker instruction hint
  ///
  /// In ar, this message translates to:
  /// **'اسحب الخريطة لتحديد موقعك'**
  String get mapPickerHint;

  /// Confirm location button
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الموقع'**
  String get confirmLocation;

  /// Location detection loading text
  ///
  /// In ar, this message translates to:
  /// **'جاري تحديد موقعك...'**
  String get detectingLocation;

  /// Location permission denied
  ///
  /// In ar, this message translates to:
  /// **'الوصول إلى الموقع مرفوض'**
  String get locationPermissionDenied;

  /// Location permission explanation
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إذن الموقع لتحديد عنوانك بدقة'**
  String get locationPermissionMessage;

  /// Open settings button
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// Empty addresses state title
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عناوين محفوظة'**
  String get noAddresses;

  /// Empty addresses state subtitle
  ///
  /// In ar, this message translates to:
  /// **'أضف عنوانك الأول لتتمكن من تلقي طلباتك'**
  String get noAddressesSubtitle;

  /// Required validation error
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get validationRequired;

  /// Invalid phone validation error
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صالح'**
  String get validationInvalidPhone;

  /// Invalid email validation error
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صالح'**
  String get validationInvalidEmail;

  /// Name too short validation error
  ///
  /// In ar, this message translates to:
  /// **'الاسم يجب أن يكون حرفين على الأقل'**
  String get validationNameTooShort;

  /// Name too long validation error
  ///
  /// In ar, this message translates to:
  /// **'الاسم طويل جداً'**
  String get validationNameTooLong;

  /// Auth success message
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدخول بنجاح'**
  String get authSuccess;

  /// Profile saved success message
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الملف الشخصي بنجاح'**
  String get profileSaved;

  /// Address saved success message
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ العنوان بنجاح'**
  String get addressSaved;

  /// Address deleted success message
  ///
  /// In ar, this message translates to:
  /// **'تم حذف العنوان'**
  String get addressDeleted;

  /// Address set as default success message
  ///
  /// In ar, this message translates to:
  /// **'تم تعيين العنوان الافتراضي'**
  String get addressSetAsDefault;

  /// Notification permission dialog title
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الإشعارات'**
  String get notificationPermissionTitle;

  /// Notification permission explanation
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات لتلقي تحديثات طلباتك فور وصولها'**
  String get notificationPermissionMessage;

  /// Allow notifications button
  ///
  /// In ar, this message translates to:
  /// **'السماح'**
  String get allowNotifications;

  /// Later notifications button
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get laterNotifications;

  /// Profile screen title
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileTitle;

  /// My orders section
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myOrders;

  /// My addresses section
  ///
  /// In ar, this message translates to:
  /// **'عناويني'**
  String get myAddresses;

  /// Settings section
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// Help and support menu item
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get helpAndSupport;

  /// About app menu item
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutApp;

  /// App version label
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get version;

  /// Coming soon placeholder
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// Home screen welcome greeting
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك 👋'**
  String get homeWelcome;

  /// Home screen question
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد اليوم؟'**
  String get homeQuestion;

  /// Home search bar hint
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مطاعم، صيدليات، متاجر...'**
  String get searchHint;

  /// Upload in progress text
  ///
  /// In ar, this message translates to:
  /// **'جاري الرفع...'**
  String get uploading;

  /// Upload failed error
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع الملف. يرجى المحاولة مجدداً.'**
  String get uploadFailed;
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
