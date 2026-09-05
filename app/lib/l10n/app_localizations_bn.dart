// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'স্মৃতি সেতু';

  @override
  String goodMorning(String name) {
    return 'সুপ্রভাত, $name';
  }

  @override
  String goodAfternoon(String name) {
    return 'শুভ অপরাহ্ন, $name';
  }

  @override
  String goodEvening(String name) {
    return 'শুভ সন্ধ্যা, $name';
  }

  @override
  String get todaySchedule => 'আজকের সময়সূচী';

  @override
  String get medicine => 'ঔষধ';

  @override
  String get memoryGame => 'স্মৃতি খেলা';

  @override
  String get attentionGame => 'মনোযোগ খেলা';

  @override
  String get visualActivity => 'দৃশ্য কার্যকলাপ';

  @override
  String get reactionGame => 'প্রতিক্রিয়া খেলা';

  @override
  String get patternGame => 'প্যাটার্ন খেলা';

  @override
  String get languageGame => 'ভাষা খেলা';

  @override
  String get executiveGame => 'নির্বাহী খেলা';

  @override
  String get statusUpcoming => 'আসন্ন';

  @override
  String get statusCompleted => 'সম্পন্ন';

  @override
  String get statusMissed => 'মিস';

  @override
  String get statusInProgress => 'চলমান';

  @override
  String get startGame => 'খেলা শুরু';

  @override
  String get howToPlay => 'কিভাবে খেলবেন';

  @override
  String get medicineTaken => 'নিয়েছি';

  @override
  String get medicineSkipped => 'এড়িয়েছি';

  @override
  String get medicineMissed => 'মিস';

  @override
  String get offlineMode =>
      'অফলাইন — আপনার কার্যকলাপ এই ডিভাইসে সংরক্ষিত হচ্ছে।';

  @override
  String get syncing => 'আপডেট সিঙ্ক হচ্ছে…';

  @override
  String synchronized(String time) {
    return 'শেষ সিঙ্ক $time';
  }

  @override
  String get notSynchronizedYet => 'এখনো সিঙ্ক হয়নি';

  @override
  String get emergency => 'জরুরি';

  @override
  String get emergencyConfirmTitle => 'সাহায্য দরকার?';

  @override
  String get emergencyConfirmMessage =>
      'এটি আপনার ডাক্তারকে সঙ্গে সঙ্গে জানাবে। নিশ্চিত?';

  @override
  String get emergencyConfirm => 'হ্যাঁ, সতর্কতা পাঠান';

  @override
  String get emergencyCancel => 'বাতিল';

  @override
  String get emergencySent => 'সাহায্যের সতর্কতা পাঠানো হয়েছে।';

  @override
  String get emergencySavedOffline =>
      'সতর্কতা সংরক্ষিত। ইন্টারনেট এলে পাঠানো হবে।';

  @override
  String get login => 'লগইন';

  @override
  String get logout => 'লগআউট';

  @override
  String get email => 'ইমেইল';

  @override
  String get phone => 'ফোন';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get register => 'নিবন্ধন';

  @override
  String get name => 'নাম';

  @override
  String get dashboard => 'ড্যাশবোর্ড';

  @override
  String get patients => 'রোগী';

  @override
  String get reports => 'রিপোর্ট';

  @override
  String get activities => 'কার্যকলাপ';

  @override
  String get medications => 'ঔষধ';

  @override
  String get messages => 'বার্তা';

  @override
  String get emergencies => 'জরুরি';

  @override
  String get settings => 'সেটিংস';

  @override
  String get pairDevice => 'ডিভাইস পেয়ার করুন';

  @override
  String get enterPairingCode => 'ডাক্তারের পেয়ারিং কোড লিখুন';

  @override
  String get pairingCode => 'পেয়ারিং কোড';

  @override
  String get pair => 'পেয়ার';

  @override
  String get totalPatients => 'মোট রোগী';

  @override
  String get patientsNeedingAttention => 'মনোযোগ প্রয়োজন';

  @override
  String get recentUpdates => 'সাম্প্রতিক আপডেট';

  @override
  String get medicationAdherence => 'ঔষধ অনুগত্য';

  @override
  String get pendingEmergencies => 'মুলতুবি জরুরি';

  @override
  String get syncStatus => 'সিঙ্ক অবস্থা';

  @override
  String get noDataAvailable => 'কোনো তথ্য নেই';

  @override
  String get insufficientData => 'অপর্যাপ্ত তথ্য';

  @override
  String get addPatient => 'রোগী যোগ';

  @override
  String pairingCodeLabel(String code) {
    return 'পেয়ারিং কোড: $code';
  }

  @override
  String get sendMessage => 'বার্তা পাঠান';

  @override
  String get typeMessage => 'বার্তা লিখুন…';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get language => 'ভাষা';

  @override
  String get notifications => 'বিজ্ঞপ্তি';

  @override
  String get accessibility => 'অ্যাক্সেসিবিলিটি';

  @override
  String get connectivity => 'সংযোগ';

  @override
  String get textSize => 'টেক্সট সাইজ';

  @override
  String get highReadability => 'উচ্চ পাঠযোগ্যতা';

  @override
  String get reducedAnimation => 'কম অ্যানিমেশন';

  @override
  String get soundPreferences => 'শব্দ';

  @override
  String pendingData(int count) {
    return 'মুলতুবি: $count আইটেম';
  }

  @override
  String get online => 'অনলাইন';

  @override
  String get offline => 'অফলাইন';

  @override
  String get noInternetSaved =>
      'ইন্টারনেট নেই। ফলাফল সংরক্ষিত এবং স্বয়ংক্রিয়ভাবে সিঙ্ক হবে।';

  @override
  String get assignGame => 'খেলা বরাদ্দ';

  @override
  String get addMedication => 'ঔষধ যোগ';

  @override
  String get dosage => 'ডোজ';

  @override
  String get frequency => 'ফ্রিকোয়েন্সি';

  @override
  String get time => 'সময়';

  @override
  String get startDate => 'শুরুর তারিখ';

  @override
  String get endDate => 'শেষ তারিখ';

  @override
  String get acknowledge => 'স্বীকার';

  @override
  String get doctorLogin => 'ডাক্তার / Caretaker লগইন';

  @override
  String get patientSetup => 'রোগী সেটআপ';

  @override
  String get iAmDoctor => 'আমি ডাক্তার / Caretaker';

  @override
  String get iAmPatient => 'আমি রোগী';

  @override
  String get welcomeSubtitle => 'অফলাইনে কাজ করে এমন যত্ন';

  @override
  String get gameMemoryCards => 'স্মৃতি কার্ড';

  @override
  String get gameMemoryCardsDesc => 'কার্ড জোড়া মনে রাখুন';

  @override
  String get gameAttentionFind => 'লক্ষ্য খুঁজুন';

  @override
  String get gameAttentionFindDesc => 'বিক্ষিপ্ততার মধ্যে খুঁজুন';

  @override
  String get gameReactionTap => 'প্রতিক্রিয়া ট্যাপ';

  @override
  String get gameReactionTapDesc => 'লক্ষ্য রঙ দেখলে ট্যাপ করুন';

  @override
  String get gamePatternSequence => 'প্যাটার্ন';

  @override
  String get gamePatternSequenceDesc => 'অনুপস্থিত অংশ পূরণ করুন';

  @override
  String get gameVisualMatch => 'দৃশ্য মিল';

  @override
  String get gameVisualMatchDesc => 'আকার দিয়ে মিলান';

  @override
  String get gameLanguageCategory => 'শব্দ বিভাগ';

  @override
  String get gameLanguageCategoryDesc => 'শব্দ বিভাগে সাজান';

  @override
  String get gameExecutiveSort => 'নিয়মে সাজান';

  @override
  String get gameExecutiveSortDesc => 'পরিবর্তনশীল নিয়মে সাজান';

  @override
  String get purpose => 'উদ্দেশ্য';

  @override
  String get whatToDo => 'কী করবেন';

  @override
  String get rules => 'নিয়ম';

  @override
  String get example => 'উদাহরণ';

  @override
  String get howItEnds => 'শেষ';

  @override
  String get score => 'স্কোর';

  @override
  String get accuracy => 'নির্ভুলতা';

  @override
  String get duration => 'সময়';

  @override
  String get finish => 'শেষ';

  @override
  String get tryAgain => 'আবার';

  @override
  String get back => 'পিছনে';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get cancel => 'বাতিল';

  @override
  String get memory => 'স্মৃতি';

  @override
  String get attention => 'মনোযোগ';

  @override
  String get reaction => 'প্রতিক্রিয়া';

  @override
  String get pattern => 'প্যাটার্ন';

  @override
  String get visual => 'দৃশ্য';

  @override
  String get language_dim => 'ভাষা';

  @override
  String get executive => 'নির্বাহী';

  @override
  String get activityAdherence => 'কার্যকলাপ অনুগত্য';

  @override
  String get weeklyTrend => 'সাপ্তাহিক প্রবণতা';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिंदी';

  @override
  String get bengali => 'বাংলা';

  @override
  String get sosButton => 'SOS';

  @override
  String get more => 'আরও';

  @override
  String get paired => 'পেয়ার হয়েছে';

  @override
  String get notPaired => 'এখনো পেয়ার হয়নি';

  @override
  String weekLabel(int n) {
    return 'সপ্তাহ $n';
  }

  @override
  String get recentlyCompletedGames => 'সম্প্রতি শেষ খেলা';

  @override
  String get pendingActivities => 'বাকি কার্যকলাপ';

  @override
  String get findLabel => 'খুঁজুন';

  @override
  String roundOf(int current, int total) {
    return 'রাউন্ড $current / $total';
  }

  @override
  String get waitForGreen => 'সবুজের জন্য অপেক্ষা করুন…';

  @override
  String get tapNow => 'এখন ট্যাপ করুন!';

  @override
  String get tooEarly => 'খুব তাড়াতাড়ি! সবুজের জন্য অপেক্ষা করুন।';

  @override
  String get evenLeftOddRight => 'জোড় ←  → বিজোড়';

  @override
  String get sortLeft => 'বাম';

  @override
  String get sortRight => 'ডান';

  @override
  String get categoryFruits => 'ফল';

  @override
  String get categoryAnimals => 'প্রাণী';

  @override
  String get categoryColors => 'রঙ';

  @override
  String patternLabel(int current, int total) {
    return 'প্যাটার্ন $current / $total';
  }

  @override
  String get callCaretaker => 'caretaker-কে কল করুন';

  @override
  String get helpMemoryPurpose => 'বস্তুর স্থান মনে রাখার অনুশীলন।';

  @override
  String get helpMemoryWhat => 'কার্ড ট্যাপ করে উল্টান। জোড়া মিলান।';

  @override
  String get helpMemoryRules => 'একসাথে দুটি কার্ড খোলা থাকতে পারে।';

  @override
  String get helpMemoryExample => 'একটি তারা দেখলে অন্য তারা খুঁজুন।';

  @override
  String get helpMemoryEnds => 'সব জোড়া মিললে শেষ।';

  @override
  String get helpAttentionPurpose => 'বিভ্রান্তির মধ্যে লক্ষ্য খুঁজুন।';

  @override
  String get helpAttentionWhat => 'উপরে দেখানো সব লক্ষ্য ট্যাপ করুন।';

  @override
  String get helpAttentionRules => 'ভুল বস্তু ট্যাপ করবেন না।';

  @override
  String get helpAttentionExample => 'লক্ষ্য বৃত্ত হলে শুধু বৃত্ত ট্যাপ করুন।';

  @override
  String get helpAttentionEnds => 'সব লক্ষ্য পাওয়া গেলে শেষ।';

  @override
  String get helpReactionPurpose => 'দৃশ্য সংকেতে কত দ্রুত সাড়া দেন।';

  @override
  String get helpReactionWhat =>
      'বৃত্ত সবুজ হলে যত তাড়াতাড়ি পারেন ট্যাপ করুন।';

  @override
  String get helpReactionRules => 'সবুজের আগে ট্যাপ করবেন না। ৫ রাউন্ড।';

  @override
  String get helpReactionExample => 'ধূসর বৃত্ত, অপেক্ষা, তারপর সবুজ — ট্যাপ।';

  @override
  String get helpReactionEnds => '৫ সফল ট্যাপের পর সময় সংরক্ষিত হয়।';

  @override
  String get helpPatternPurpose => 'অনুক্রমের পরের অংশ চিনুন।';

  @override
  String get helpPatternWhat => 'প্যাটার্ন দেখে অনুপস্থিত অংশ বেছে নিন।';

  @override
  String get helpPatternRules => 'প্যাটার্ন সম্পূর্ণ করে এমন বিকল্প বেছে নিন।';

  @override
  String get helpPatternExample => 'লাল, নীল, লাল, নীল — পরেরটি লাল।';

  @override
  String get helpPatternEnds => '৫টি প্যাটার্ন শেষ করুন।';

  @override
  String get helpVisualPurpose => 'আকৃতি দিক দিয়ে মিলান।';

  @override
  String get helpVisualWhat => 'লক্ষ্যের দিকের সাথে মিলে এমন আকৃতি বেছে নিন।';

  @override
  String get helpVisualRules => 'প্রতি রাউন্ডে একটি সঠিক উত্তর।';

  @override
  String get helpVisualExample => 'উপর তীরের সাথে উপর তীর।';

  @override
  String get helpVisualEnds => '৫ রাউন্ড শেষ করুন।';

  @override
  String get helpLanguagePurpose => 'শব্দকে বিভাগে রাখা।';

  @override
  String get helpLanguageWhat => 'শব্দ পড়ে সঠিক বিভাগ ট্যাপ করুন।';

  @override
  String get helpLanguageRules => 'ফল, প্রাণী বা রঙ বেছে নিন।';

  @override
  String get helpLanguageExample => 'আপেল ফলের মধ্যে পড়ে।';

  @override
  String get helpLanguageEnds => '৬টি শব্দ সাজান।';

  @override
  String get helpExecutivePurpose => 'নিয়ম অনুসারে সাজানো।';

  @override
  String get helpExecutiveWhat => 'জোড় বামে, বিজোড় ডানে।';

  @override
  String get helpExecutiveRules => 'জোড় সংখ্যা বাম, বিজোড় ডান।';

  @override
  String get helpExecutiveExample => '৪ বামে, ৭ ডানে।';

  @override
  String get helpExecutiveEnds => '৮টি সংখ্যা সাজান।';
}
