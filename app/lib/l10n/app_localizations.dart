import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smriti Setu'**
  String get appTitle;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning, {name}'**
  String goodMorning(String name);

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon, {name}'**
  String goodAfternoon(String name);

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening, {name}'**
  String goodEvening(String name);

  /// No description provided for @todaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaySchedule;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @memoryGame.
  ///
  /// In en, this message translates to:
  /// **'Memory Game'**
  String get memoryGame;

  /// No description provided for @attentionGame.
  ///
  /// In en, this message translates to:
  /// **'Attention Game'**
  String get attentionGame;

  /// No description provided for @visualActivity.
  ///
  /// In en, this message translates to:
  /// **'Visual Activity'**
  String get visualActivity;

  /// No description provided for @reactionGame.
  ///
  /// In en, this message translates to:
  /// **'Reaction Game'**
  String get reactionGame;

  /// No description provided for @patternGame.
  ///
  /// In en, this message translates to:
  /// **'Pattern Game'**
  String get patternGame;

  /// No description provided for @languageGame.
  ///
  /// In en, this message translates to:
  /// **'Language Game'**
  String get languageGame;

  /// No description provided for @executiveGame.
  ///
  /// In en, this message translates to:
  /// **'Executive Game'**
  String get executiveGame;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @medicineTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get medicineTaken;

  /// No description provided for @medicineSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get medicineSkipped;

  /// No description provided for @medicineMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get medicineMissed;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline — Your activities are being saved on this device.'**
  String get offlineMode;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing updates…'**
  String get syncing;

  /// No description provided for @synchronized.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String synchronized(String time);

  /// No description provided for @notSynchronizedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synchronized yet'**
  String get notSynchronizedYet;

  /// No description provided for @emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergency;

  /// No description provided for @emergencyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Need Help?'**
  String get emergencyConfirmTitle;

  /// No description provided for @emergencyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will alert your doctor/caretaker immediately. Are you sure?'**
  String get emergencyConfirmMessage;

  /// No description provided for @emergencyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, Send Alert'**
  String get emergencyConfirm;

  /// No description provided for @emergencyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get emergencyCancel;

  /// No description provided for @emergencySent.
  ///
  /// In en, this message translates to:
  /// **'Help alert sent. Your doctor has been notified.'**
  String get emergencySent;

  /// No description provided for @emergencySavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Alert saved. It will be sent when internet is available.'**
  String get emergencySavedOffline;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @patients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patients;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @medications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get medications;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @emergencies.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get emergencies;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @pairDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair Your Device'**
  String get pairDevice;

  /// No description provided for @enterPairingCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the pairing code from your doctor'**
  String get enterPairingCode;

  /// No description provided for @pairingCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing Code'**
  String get pairingCode;

  /// No description provided for @pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// No description provided for @totalPatients.
  ///
  /// In en, this message translates to:
  /// **'Total Patients'**
  String get totalPatients;

  /// No description provided for @patientsNeedingAttention.
  ///
  /// In en, this message translates to:
  /// **'Patients Needing Attention'**
  String get patientsNeedingAttention;

  /// No description provided for @recentUpdates.
  ///
  /// In en, this message translates to:
  /// **'Recent Updates'**
  String get recentUpdates;

  /// No description provided for @medicationAdherence.
  ///
  /// In en, this message translates to:
  /// **'Medication Adherence'**
  String get medicationAdherence;

  /// No description provided for @pendingEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Pending Emergencies'**
  String get pendingEmergencies;

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @insufficientData.
  ///
  /// In en, this message translates to:
  /// **'Insufficient data available'**
  String get insufficientData;

  /// No description provided for @addPatient.
  ///
  /// In en, this message translates to:
  /// **'Add Patient'**
  String get addPatient;

  /// No description provided for @pairingCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing Code: {code}'**
  String pairingCodeLabel(String code);

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get sendMessage;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get typeMessage;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @connectivity.
  ///
  /// In en, this message translates to:
  /// **'Connectivity'**
  String get connectivity;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSize;

  /// No description provided for @highReadability.
  ///
  /// In en, this message translates to:
  /// **'High Readability'**
  String get highReadability;

  /// No description provided for @reducedAnimation.
  ///
  /// In en, this message translates to:
  /// **'Reduced Animation'**
  String get reducedAnimation;

  /// No description provided for @soundPreferences.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundPreferences;

  /// No description provided for @pendingData.
  ///
  /// In en, this message translates to:
  /// **'Pending data: {count} items'**
  String pendingData(int count);

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @noInternetSaved.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Your results have been saved and will sync automatically.'**
  String get noInternetSaved;

  /// No description provided for @assignGame.
  ///
  /// In en, this message translates to:
  /// **'Assign Game'**
  String get assignGame;

  /// No description provided for @addMedication.
  ///
  /// In en, this message translates to:
  /// **'Add Medication'**
  String get addMedication;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosage;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @acknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get acknowledge;

  /// No description provided for @doctorLogin.
  ///
  /// In en, this message translates to:
  /// **'Doctor / Caretaker Login'**
  String get doctorLogin;

  /// No description provided for @patientSetup.
  ///
  /// In en, this message translates to:
  /// **'Patient Setup'**
  String get patientSetup;

  /// No description provided for @iAmDoctor.
  ///
  /// In en, this message translates to:
  /// **'I am a Doctor / Caretaker'**
  String get iAmDoctor;

  /// No description provided for @iAmPatient.
  ///
  /// In en, this message translates to:
  /// **'I am a Patient'**
  String get iAmPatient;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Patient care that works offline'**
  String get welcomeSubtitle;

  /// No description provided for @gameMemoryCards.
  ///
  /// In en, this message translates to:
  /// **'Memory Cards'**
  String get gameMemoryCards;

  /// No description provided for @gameMemoryCardsDesc.
  ///
  /// In en, this message translates to:
  /// **'Remember and match pairs of cards'**
  String get gameMemoryCardsDesc;

  /// No description provided for @gameAttentionFind.
  ///
  /// In en, this message translates to:
  /// **'Find the Target'**
  String get gameAttentionFind;

  /// No description provided for @gameAttentionFindDesc.
  ///
  /// In en, this message translates to:
  /// **'Find specific objects among distractors'**
  String get gameAttentionFindDesc;

  /// No description provided for @gameReactionTap.
  ///
  /// In en, this message translates to:
  /// **'Reaction Tap'**
  String get gameReactionTap;

  /// No description provided for @gameReactionTapDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap when you see the target color'**
  String get gameReactionTapDesc;

  /// No description provided for @gamePatternSequence.
  ///
  /// In en, this message translates to:
  /// **'Pattern Sequence'**
  String get gamePatternSequence;

  /// No description provided for @gamePatternSequenceDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete the missing pattern element'**
  String get gamePatternSequenceDesc;

  /// No description provided for @gameVisualMatch.
  ///
  /// In en, this message translates to:
  /// **'Visual Match'**
  String get gameVisualMatch;

  /// No description provided for @gameVisualMatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Match shapes by orientation'**
  String get gameVisualMatchDesc;

  /// No description provided for @gameLanguageCategory.
  ///
  /// In en, this message translates to:
  /// **'Word Categories'**
  String get gameLanguageCategory;

  /// No description provided for @gameLanguageCategoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Sort words into categories'**
  String get gameLanguageCategoryDesc;

  /// No description provided for @gameExecutiveSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by Rules'**
  String get gameExecutiveSort;

  /// No description provided for @gameExecutiveSortDesc.
  ///
  /// In en, this message translates to:
  /// **'Sort items following changing rules'**
  String get gameExecutiveSortDesc;

  /// No description provided for @purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purpose;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to Do'**
  String get whatToDo;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get example;

  /// No description provided for @howItEnds.
  ///
  /// In en, this message translates to:
  /// **'How It Ends'**
  String get howItEnds;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @attention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get attention;

  /// No description provided for @reaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get reaction;

  /// No description provided for @pattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern Recognition'**
  String get pattern;

  /// No description provided for @visual.
  ///
  /// In en, this message translates to:
  /// **'Visual/Spatial'**
  String get visual;

  /// No description provided for @language_dim.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language_dim;

  /// No description provided for @executive.
  ///
  /// In en, this message translates to:
  /// **'Executive Function'**
  String get executive;

  /// No description provided for @activityAdherence.
  ///
  /// In en, this message translates to:
  /// **'Activity Adherence'**
  String get activityAdherence;

  /// No description provided for @weeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly Trend'**
  String get weeklyTrend;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @bengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get bengali;

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;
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
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
