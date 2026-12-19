// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TailorMaster';

  @override
  String get appTagline => 'Precision Pattern Studio';

  @override
  String get navHome => 'Home';

  @override
  String get navStudio => 'Studio';

  @override
  String get navDrafts => 'Drafts';

  @override
  String get navCustomers => 'Customers';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start First Pattern';

  @override
  String get onboardingStep1Title => 'Pick your measurement unit';

  @override
  String get onboardingStep1Body =>
      'You can switch between inches and centimeters anytime without losing precision.';

  @override
  String get onboardingUnitInches => 'Inches (in)';

  @override
  String get onboardingUnitCm => 'Centimeters (cm)';

  @override
  String get onboardingDefaultMargin => 'Default Side Seam Margin';

  @override
  String get onboardingStep2Title => 'How do you cut your patterns?';

  @override
  String get onboardingStep2Body =>
      'This highlights your preferred output first. All modes stay available.';

  @override
  String get cutModeGuide => 'Chalk & Tape Guide';

  @override
  String get cutModeGuideDesc => 'Zero hardware — step-by-step marks on phone';

  @override
  String get cutModePdf => 'A4 / A3 Printer';

  @override
  String get cutModePdfDesc => 'True-scale tiled PDF with ruler check';

  @override
  String get cutModePlotter => '24\" Plotter / Print Shop';

  @override
  String get cutModePlotterDesc => 'Full-scale roll PDF, HPGL .plt & DXF';

  @override
  String get cutModeProjector => 'Overhead Projector';

  @override
  String get cutModeProjectorDesc => 'High-contrast projection onto cloth';

  @override
  String get homeGreeting => 'Create a new pattern';

  @override
  String get homeHeroTitle => 'New Blouse Pattern';

  @override
  String get homeHeroSubtitle =>
      '3-Dart, 4-Dart, Princess, Katori & Sabyasachi';

  @override
  String get homeSoonChuridar => 'Churidar · Soon';

  @override
  String get homeSoonKids => 'Kids · Soon';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeQuickSizeChart => 'Size Chart 28–46';

  @override
  String get homeQuickSample => 'Sample Size 36';

  @override
  String get homeRecentDrafts => 'Recent Drafts';

  @override
  String get homeEmptyTitle => 'No drafts yet';

  @override
  String get homeEmptyBody =>
      'Start a new blouse pattern to generate exact, true-scale cutting markings.';

  @override
  String get studioComingTitle => 'Pattern Studio';

  @override
  String get studioComingBody =>
      'Style Builder, Technical Sketch, Measurements & live Pattern Canvas arrive in Phases 3–6.';

  @override
  String get draftsEmptyTitle => 'Saved drafts appear here';

  @override
  String get draftsEmptyBody =>
      'Every blouse draft is stored safely offline with immutable measurement snapshots.';

  @override
  String get customersEmptyTitle => 'No customers saved yet';

  @override
  String get customersEmptyBody =>
      'Save repeat measurement profiles and trial versions for quick re-drafting.';

  @override
  String get settingsUnitsSection => 'Units & Drafting Defaults';

  @override
  String get settingsUnitLabel => 'Measurement Unit';

  @override
  String get settingsSideSeamLabel => 'Default Side Seam Allowance';

  @override
  String get settingsAppearanceSection => 'Studio Theme';

  @override
  String get settingsOnboardingReplay => 'Replay Onboarding';

  @override
  String get settingsAboutSection => 'About TailorMaster';

  @override
  String get settingsVersionLabel => 'Version';
}
