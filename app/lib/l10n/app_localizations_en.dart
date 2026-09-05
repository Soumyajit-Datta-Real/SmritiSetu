// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smriti Setu';

  @override
  String goodMorning(String name) {
    return 'Good Morning, $name';
  }

  @override
  String goodAfternoon(String name) {
    return 'Good Afternoon, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Good Evening, $name';
  }

  @override
  String get todaySchedule => 'Today\'s Schedule';

  @override
  String get medicine => 'Medicine';

  @override
  String get memoryGame => 'Memory Game';

  @override
  String get attentionGame => 'Attention Game';

  @override
  String get visualActivity => 'Visual Activity';

  @override
  String get reactionGame => 'Reaction Game';

  @override
  String get patternGame => 'Pattern Game';

  @override
  String get languageGame => 'Language Game';

  @override
  String get executiveGame => 'Executive Game';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get startGame => 'Start Game';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get medicineTaken => 'Taken';

  @override
  String get medicineSkipped => 'Skipped';

  @override
  String get medicineMissed => 'Missed';

  @override
  String get offlineMode =>
      'Offline — Your activities are being saved on this device.';

  @override
  String get syncing => 'Syncing updates…';

  @override
  String synchronized(String time) {
    return 'Last synced $time';
  }

  @override
  String get notSynchronizedYet => 'Not synchronized yet';

  @override
  String get emergency => 'Emergency';

  @override
  String get emergencyConfirmTitle => 'Need Help?';

  @override
  String get emergencyConfirmMessage =>
      'This will alert your doctor/caretaker immediately. Are you sure?';

  @override
  String get emergencyConfirm => 'Yes, Send Alert';

  @override
  String get emergencyCancel => 'Cancel';

  @override
  String get emergencySent => 'Help alert sent. Your doctor has been notified.';

  @override
  String get emergencySavedOffline =>
      'Alert saved. It will be sent when internet is available.';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get password => 'Password';

  @override
  String get register => 'Register';

  @override
  String get name => 'Name';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get patients => 'Patients';

  @override
  String get reports => 'Reports';

  @override
  String get activities => 'Activities';

  @override
  String get medications => 'Medications';

  @override
  String get messages => 'Messages';

  @override
  String get emergencies => 'Emergencies';

  @override
  String get settings => 'Settings';

  @override
  String get pairDevice => 'Pair Your Device';

  @override
  String get enterPairingCode => 'Enter the pairing code from your doctor';

  @override
  String get pairingCode => 'Pairing Code';

  @override
  String get pair => 'Pair';

  @override
  String get totalPatients => 'Total Patients';

  @override
  String get patientsNeedingAttention => 'Patients Needing Attention';

  @override
  String get recentUpdates => 'Recent Updates';

  @override
  String get medicationAdherence => 'Medication Adherence';

  @override
  String get pendingEmergencies => 'Pending Emergencies';

  @override
  String get syncStatus => 'Sync Status';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String get insufficientData => 'Insufficient data available';

  @override
  String get addPatient => 'Add Patient';

  @override
  String pairingCodeLabel(String code) {
    return 'Pairing Code: $code';
  }

  @override
  String get sendMessage => 'Send Message';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String get account => 'Account';

  @override
  String get language => 'Language';

  @override
  String get notifications => 'Notifications';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get connectivity => 'Connectivity';

  @override
  String get textSize => 'Text Size';

  @override
  String get highReadability => 'High Readability';

  @override
  String get reducedAnimation => 'Reduced Animation';

  @override
  String get soundPreferences => 'Sound';

  @override
  String pendingData(int count) {
    return 'Pending data: $count items';
  }

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get noInternetSaved =>
      'No internet connection. Your results have been saved and will sync automatically.';

  @override
  String get assignGame => 'Assign Game';

  @override
  String get addMedication => 'Add Medication';

  @override
  String get dosage => 'Dosage';

  @override
  String get frequency => 'Frequency';

  @override
  String get time => 'Time';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get acknowledge => 'Acknowledge';

  @override
  String get doctorLogin => 'Doctor / Caretaker Login';

  @override
  String get patientSetup => 'Patient Setup';

  @override
  String get iAmDoctor => 'I am a Doctor / Caretaker';

  @override
  String get iAmPatient => 'I am a Patient';

  @override
  String get welcomeSubtitle => 'Patient care that works offline';

  @override
  String get gameMemoryCards => 'Memory Cards';

  @override
  String get gameMemoryCardsDesc => 'Remember and match pairs of cards';

  @override
  String get gameAttentionFind => 'Find the Target';

  @override
  String get gameAttentionFindDesc => 'Find specific objects among distractors';

  @override
  String get gameReactionTap => 'Reaction Tap';

  @override
  String get gameReactionTapDesc => 'Tap when you see the target color';

  @override
  String get gamePatternSequence => 'Pattern Sequence';

  @override
  String get gamePatternSequenceDesc => 'Complete the missing pattern element';

  @override
  String get gameVisualMatch => 'Visual Match';

  @override
  String get gameVisualMatchDesc => 'Match shapes by orientation';

  @override
  String get gameLanguageCategory => 'Word Categories';

  @override
  String get gameLanguageCategoryDesc => 'Sort words into categories';

  @override
  String get gameExecutiveSort => 'Sort by Rules';

  @override
  String get gameExecutiveSortDesc => 'Sort items following changing rules';

  @override
  String get purpose => 'Purpose';

  @override
  String get whatToDo => 'What to Do';

  @override
  String get rules => 'Rules';

  @override
  String get example => 'Example';

  @override
  String get howItEnds => 'How It Ends';

  @override
  String get score => 'Score';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get duration => 'Duration';

  @override
  String get finish => 'Finish';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get memory => 'Memory';

  @override
  String get attention => 'Attention';

  @override
  String get reaction => 'Reaction';

  @override
  String get pattern => 'Pattern Recognition';

  @override
  String get visual => 'Visual/Spatial';

  @override
  String get language_dim => 'Language';

  @override
  String get executive => 'Executive Function';

  @override
  String get activityAdherence => 'Activity Adherence';

  @override
  String get weeklyTrend => 'Weekly Trend';

  @override
  String get english => 'English';

  @override
  String get hindi => 'Hindi';

  @override
  String get bengali => 'Bengali';

  @override
  String get sosButton => 'SOS';

  @override
  String get more => 'More';

  @override
  String get paired => 'Paired';

  @override
  String get notPaired => 'Not paired yet';

  @override
  String weekLabel(int n) {
    return 'Week $n';
  }

  @override
  String get recentlyCompletedGames => 'Recently completed games';

  @override
  String get pendingActivities => 'Pending activities';

  @override
  String get findLabel => 'Find';

  @override
  String roundOf(int current, int total) {
    return 'Round $current / $total';
  }

  @override
  String get waitForGreen => 'Wait for green…';

  @override
  String get tapNow => 'Tap now!';

  @override
  String get tooEarly => 'Too early! Wait for green.';

  @override
  String get evenLeftOddRight => 'Even ←  → Odd';

  @override
  String get sortLeft => 'Left';

  @override
  String get sortRight => 'Right';

  @override
  String get categoryFruits => 'Fruits';

  @override
  String get categoryAnimals => 'Animals';

  @override
  String get categoryColors => 'Colors';

  @override
  String patternLabel(int current, int total) {
    return 'Pattern $current / $total';
  }

  @override
  String get callCaretaker => 'Call caretaker';

  @override
  String get helpMemoryPurpose =>
      'Practice remembering where objects are located.';

  @override
  String get helpMemoryWhat => 'Tap cards to flip them. Find matching pairs.';

  @override
  String get helpMemoryRules =>
      'Only two cards can be open at a time. Match all pairs to finish.';

  @override
  String get helpMemoryExample =>
      'If you see a star on one card, find the other star.';

  @override
  String get helpMemoryEnds => 'The activity ends when all pairs are matched.';

  @override
  String get helpAttentionPurpose =>
      'Practice focusing on specific objects among distractions.';

  @override
  String get helpAttentionWhat =>
      'Find and tap all target objects shown at the top.';

  @override
  String get helpAttentionRules =>
      'Do not tap wrong objects. Find all targets.';

  @override
  String get helpAttentionExample =>
      'If the target is a circle, tap only circles.';

  @override
  String get helpAttentionEnds =>
      'The activity ends when all targets are found.';

  @override
  String get helpReactionPurpose =>
      'Measure how quickly you respond to a visual cue.';

  @override
  String get helpReactionWhat =>
      'Wait for the circle to turn green, then tap as fast as you can.';

  @override
  String get helpReactionRules =>
      'Do not tap before green appears. Complete 5 rounds.';

  @override
  String get helpReactionExample => 'Gray circle, wait, then green — tap.';

  @override
  String get helpReactionEnds =>
      'After 5 successful taps, your times are saved.';

  @override
  String get helpPatternPurpose =>
      'Identify the next element in a visual sequence.';

  @override
  String get helpPatternWhat =>
      'Look at the pattern and select the missing piece.';

  @override
  String get helpPatternRules =>
      'Choose the option that completes the pattern.';

  @override
  String get helpPatternExample => 'Red, blue, red, blue — next is red.';

  @override
  String get helpPatternEnds => 'Complete 5 patterns to finish.';

  @override
  String get helpVisualPurpose =>
      'Practice matching shapes by their orientation.';

  @override
  String get helpVisualWhat =>
      'Select the shape that matches the target orientation.';

  @override
  String get helpVisualRules => 'Only one option is correct per round.';

  @override
  String get helpVisualExample =>
      'An arrow pointing up matches another arrow pointing up.';

  @override
  String get helpVisualEnds => 'Complete 5 rounds.';

  @override
  String get helpLanguagePurpose => 'Practice grouping words into categories.';

  @override
  String get helpLanguageWhat => 'Read the word and tap the correct category.';

  @override
  String get helpLanguageRules => 'Choose fruits, animals, or colors.';

  @override
  String get helpLanguageExample => 'Apple belongs with fruits.';

  @override
  String get helpLanguageEnds => 'Sort 6 words to finish.';

  @override
  String get helpExecutivePurpose => 'Practice sorting items by a simple rule.';

  @override
  String get helpExecutiveWhat => 'Sort numbers: left for even, right for odd.';

  @override
  String get helpExecutiveRules =>
      'Tap left for even numbers, right for odd numbers.';

  @override
  String get helpExecutiveExample => '4 goes left, 7 goes right.';

  @override
  String get helpExecutiveEnds => 'Sort 8 numbers to finish.';
}
