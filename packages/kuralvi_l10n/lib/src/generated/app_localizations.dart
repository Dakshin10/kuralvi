import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of KuralviLocalizations
/// returned by `KuralviLocalizations.of(context)`.
///
/// Applications need to include `KuralviLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: KuralviLocalizations.localizationsDelegates,
///   supportedLocales: KuralviLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the KuralviLocalizations.supportedLocales
/// property.
abstract class KuralviLocalizations {
  KuralviLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static KuralviLocalizations of(BuildContext context) {
    return Localizations.of<KuralviLocalizations>(
      context,
      KuralviLocalizations,
    )!;
  }

  static const LocalizationsDelegate<KuralviLocalizations> delegate =
      _KuralviLocalizationsDelegate();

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
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ta, this message translates to:
  /// **'குரல்வி'**
  String get appTitle;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In ta, this message translates to:
  /// **'மொழியைத் தேர்வு செய்யவும்'**
  String get chooseLanguageTitle;

  /// No description provided for @languageTamil.
  ///
  /// In ta, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @languageEnglish.
  ///
  /// In ta, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @navHome.
  ///
  /// In ta, this message translates to:
  /// **'முகப்பு'**
  String get navHome;

  /// No description provided for @navWork.
  ///
  /// In ta, this message translates to:
  /// **'வேலை'**
  String get navWork;

  /// No description provided for @navOrders.
  ///
  /// In ta, this message translates to:
  /// **'ஆர்டர்கள்'**
  String get navOrders;

  /// No description provided for @navEarnings.
  ///
  /// In ta, this message translates to:
  /// **'சம்பளம்'**
  String get navEarnings;

  /// No description provided for @navGroup.
  ///
  /// In ta, this message translates to:
  /// **'குழு'**
  String get navGroup;

  /// No description provided for @navMore.
  ///
  /// In ta, this message translates to:
  /// **'மேலும்'**
  String get navMore;

  /// No description provided for @navSpeak.
  ///
  /// In ta, this message translates to:
  /// **'பேச'**
  String get navSpeak;

  /// No description provided for @micTapToSpeak.
  ///
  /// In ta, this message translates to:
  /// **'பேச அழுத்தவும்'**
  String get micTapToSpeak;

  /// No description provided for @micListening.
  ///
  /// In ta, this message translates to:
  /// **'கேட்கிறது...'**
  String get micListening;

  /// No description provided for @micProcessing.
  ///
  /// In ta, this message translates to:
  /// **'புரிந்துகொள்கிறது...'**
  String get micProcessing;

  /// No description provided for @micErrorRetry.
  ///
  /// In ta, this message translates to:
  /// **'மறுபடியும் சொல்லுங்கள்'**
  String get micErrorRetry;

  /// No description provided for @readAloud.
  ///
  /// In ta, this message translates to:
  /// **'படிச்சு காட்டு'**
  String get readAloud;

  /// No description provided for @suggestedByKuralvi.
  ///
  /// In ta, this message translates to:
  /// **'குரல்வி பரிந்துரை'**
  String get suggestedByKuralvi;

  /// No description provided for @approve.
  ///
  /// In ta, this message translates to:
  /// **'அனுமதி'**
  String get approve;

  /// No description provided for @edit.
  ///
  /// In ta, this message translates to:
  /// **'திருத்து'**
  String get edit;

  /// No description provided for @notNow.
  ///
  /// In ta, this message translates to:
  /// **'இப்போது வேண்டாம்'**
  String get notNow;

  /// No description provided for @confirm.
  ///
  /// In ta, this message translates to:
  /// **'சரி'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In ta, this message translates to:
  /// **'ரத்து'**
  String get cancel;

  /// No description provided for @whyQuestion.
  ///
  /// In ta, this message translates to:
  /// **'ஏன்?'**
  String get whyQuestion;

  /// No description provided for @syncSavedLocally.
  ///
  /// In ta, this message translates to:
  /// **'போனில் சேமிக்கப்பட்டது'**
  String get syncSavedLocally;

  /// No description provided for @syncQueued.
  ///
  /// In ta, this message translates to:
  /// **'அனுப்ப காத்திருக்கிறது'**
  String get syncQueued;

  /// No description provided for @syncSynced.
  ///
  /// In ta, this message translates to:
  /// **'சேமிக்கப்பட்டது'**
  String get syncSynced;

  /// No description provided for @syncDelivered.
  ///
  /// In ta, this message translates to:
  /// **'அவர் போனில் சேர்ந்தது'**
  String get syncDelivered;

  /// No description provided for @statusOnTrack.
  ///
  /// In ta, this message translates to:
  /// **'சரியான வேகம்'**
  String get statusOnTrack;

  /// No description provided for @statusBehind.
  ///
  /// In ta, this message translates to:
  /// **'பின்தங்கியுள்ளது'**
  String get statusBehind;

  /// No description provided for @statusPaidSimulated.
  ///
  /// In ta, this message translates to:
  /// **'செலுத்தப்பட்டது (மாதிரி)'**
  String get statusPaidSimulated;

  /// No description provided for @statusWaiting.
  ///
  /// In ta, this message translates to:
  /// **'காத்திருக்கிறது'**
  String get statusWaiting;

  /// No description provided for @simulatedDisclosure.
  ///
  /// In ta, this message translates to:
  /// **'மாதிரி — உண்மையான பணம் மாற்றப்படவில்லை'**
  String get simulatedDisclosure;

  /// No description provided for @sandboxBadge.
  ///
  /// In ta, this message translates to:
  /// **'மாதிரி (Sandbox)'**
  String get sandboxBadge;

  /// No description provided for @roadmapBanner.
  ///
  /// In ta, this message translates to:
  /// **'வருகிறது — இந்த முன்மாதிரியில் இல்லை'**
  String get roadmapBanner;

  /// No description provided for @pinCountProgress.
  ///
  /// In ta, this message translates to:
  /// **'{count} / {total}'**
  String pinCountProgress(int count, int total);

  /// No description provided for @roleMember.
  ///
  /// In ta, this message translates to:
  /// **'உறுப்பினர்'**
  String get roleMember;

  /// No description provided for @roleLeader.
  ///
  /// In ta, this message translates to:
  /// **'தலைவி'**
  String get roleLeader;

  /// No description provided for @roleApprover.
  ///
  /// In ta, this message translates to:
  /// **'இரண்டாம் ஒப்பந்ததாரர்'**
  String get roleApprover;

  /// No description provided for @roleOperator.
  ///
  /// In ta, this message translates to:
  /// **'உதவியாளர்'**
  String get roleOperator;

  /// No description provided for @switchProfile.
  ///
  /// In ta, this message translates to:
  /// **'சுயவிவரத்தை மாற்று'**
  String get switchProfile;

  /// No description provided for @exitPrompt.
  ///
  /// In ta, this message translates to:
  /// **'வெளியேற வேண்டுமா?'**
  String get exitPrompt;

  /// No description provided for @settingsTitle.
  ///
  /// In ta, this message translates to:
  /// **'அமைப்புகள் & ஒத்திசைவு'**
  String get settingsTitle;

  /// No description provided for @helpTitle.
  ///
  /// In ta, this message translates to:
  /// **'உதவி'**
  String get helpTitle;

  /// No description provided for @componentGalleryTitle.
  ///
  /// In ta, this message translates to:
  /// **'கூறு காட்சியகம் (Debug)'**
  String get componentGalleryTitle;

  /// No description provided for @quorumTitle.
  ///
  /// In ta, this message translates to:
  /// **'குழு ஒப்புதல் பட்டியல்'**
  String get quorumTitle;
}

class _KuralviLocalizationsDelegate
    extends LocalizationsDelegate<KuralviLocalizations> {
  const _KuralviLocalizationsDelegate();

  @override
  Future<KuralviLocalizations> load(Locale locale) {
    return SynchronousFuture<KuralviLocalizations>(
      lookupKuralviLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_KuralviLocalizationsDelegate old) => false;
}

KuralviLocalizations lookupKuralviLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return KuralviLocalizationsEn();
    case 'ta':
      return KuralviLocalizationsTa();
  }

  throw FlutterError(
    'KuralviLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
