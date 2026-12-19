import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TailorMaster'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Precision Pattern Studio'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get navDrafts;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start First Pattern'**
  String get onboardingStart;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick your measurement unit'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Body.
  ///
  /// In en, this message translates to:
  /// **'You can switch between inches and centimeters anytime without losing precision.'**
  String get onboardingStep1Body;

  /// No description provided for @onboardingUnitInches.
  ///
  /// In en, this message translates to:
  /// **'Inches (in)'**
  String get onboardingUnitInches;

  /// No description provided for @onboardingUnitCm.
  ///
  /// In en, this message translates to:
  /// **'Centimeters (cm)'**
  String get onboardingUnitCm;

  /// No description provided for @onboardingDefaultMargin.
  ///
  /// In en, this message translates to:
  /// **'Default Side Seam Margin'**
  String get onboardingDefaultMargin;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'How do you cut your patterns?'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Body.
  ///
  /// In en, this message translates to:
  /// **'This highlights your preferred output first. All modes stay available.'**
  String get onboardingStep2Body;

  /// No description provided for @cutModeGuide.
  ///
  /// In en, this message translates to:
  /// **'Chalk & Tape Guide'**
  String get cutModeGuide;

  /// No description provided for @cutModeGuideDesc.
  ///
  /// In en, this message translates to:
  /// **'Zero hardware — step-by-step marks on phone'**
  String get cutModeGuideDesc;

  /// No description provided for @cutModePdf.
  ///
  /// In en, this message translates to:
  /// **'A4 / A3 Printer'**
  String get cutModePdf;

  /// No description provided for @cutModePdfDesc.
  ///
  /// In en, this message translates to:
  /// **'True-scale tiled PDF with ruler check'**
  String get cutModePdfDesc;

  /// No description provided for @cutModePlotter.
  ///
  /// In en, this message translates to:
  /// **'24\" Plotter / Print Shop'**
  String get cutModePlotter;

  /// No description provided for @cutModePlotterDesc.
  ///
  /// In en, this message translates to:
  /// **'Full-scale roll PDF, HPGL .plt & DXF'**
  String get cutModePlotterDesc;

  /// No description provided for @cutModeProjector.
  ///
  /// In en, this message translates to:
  /// **'Overhead Projector'**
  String get cutModeProjector;

  /// No description provided for @cutModeProjectorDesc.
  ///
  /// In en, this message translates to:
  /// **'High-contrast projection onto cloth'**
  String get cutModeProjectorDesc;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Create a new pattern'**
  String get homeGreeting;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'New Blouse Pattern'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'3-Dart, 4-Dart, Princess, Katori & Sabyasachi'**
  String get homeHeroSubtitle;

  /// No description provided for @homeSoonChuridar.
  ///
  /// In en, this message translates to:
  /// **'Churidar · Soon'**
  String get homeSoonChuridar;

  /// No description provided for @homeSoonKids.
  ///
  /// In en, this message translates to:
  /// **'Kids · Soon'**
  String get homeSoonKids;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeQuickSizeChart.
  ///
  /// In en, this message translates to:
  /// **'Size Chart 28–46'**
  String get homeQuickSizeChart;

  /// No description provided for @homeQuickSample.
  ///
  /// In en, this message translates to:
  /// **'Sample Size 36'**
  String get homeQuickSample;

  /// No description provided for @homeRecentDrafts.
  ///
  /// In en, this message translates to:
  /// **'Recent Drafts'**
  String get homeRecentDrafts;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No drafts yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a new blouse pattern to generate exact, true-scale cutting markings.'**
  String get homeEmptyBody;

  /// No description provided for @studioComingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pattern Studio'**
  String get studioComingTitle;

  /// No description provided for @studioComingBody.
  ///
  /// In en, this message translates to:
  /// **'Style Builder, Technical Sketch, Measurements & live Pattern Canvas arrive in Phases 3–6.'**
  String get studioComingBody;

  /// No description provided for @draftsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved drafts appear here'**
  String get draftsEmptyTitle;

  /// No description provided for @draftsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every blouse draft is stored safely offline with immutable measurement snapshots.'**
  String get draftsEmptyBody;

  /// No description provided for @customersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers saved yet'**
  String get customersEmptyTitle;

  /// No description provided for @customersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save repeat measurement profiles and trial versions for quick re-drafting.'**
  String get customersEmptyBody;

  /// No description provided for @settingsUnitsSection.
  ///
  /// In en, this message translates to:
  /// **'Units & Drafting Defaults'**
  String get settingsUnitsSection;

  /// No description provided for @settingsUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Measurement Unit'**
  String get settingsUnitLabel;

  /// No description provided for @settingsSideSeamLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Side Seam Allowance'**
  String get settingsSideSeamLabel;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Studio Theme'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsOnboardingReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay Onboarding'**
  String get settingsOnboardingReplay;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About TailorMaster'**
  String get settingsAboutSection;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
