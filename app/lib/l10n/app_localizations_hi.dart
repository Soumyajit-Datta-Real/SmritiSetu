// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'स्मृति सेतु';

  @override
  String goodMorning(String name) {
    return 'सुप्रभात, $name';
  }

  @override
  String goodAfternoon(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String goodEvening(String name) {
    return 'शुभ संध्या, $name';
  }

  @override
  String get todaySchedule => 'आज का कार्यक्रम';

  @override
  String get medicine => 'दवा';

  @override
  String get memoryGame => 'स्मृति खेल';

  @override
  String get attentionGame => 'ध्यान खेल';

  @override
  String get visualActivity => 'दृश्य गतिविधि';

  @override
  String get reactionGame => 'प्रतिक्रिया खेल';

  @override
  String get patternGame => 'पैटर्न खेल';

  @override
  String get languageGame => 'भाषा खेल';

  @override
  String get executiveGame => 'कार्यकारी खेल';

  @override
  String get statusUpcoming => 'आगामी';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get statusMissed => 'छूटा';

  @override
  String get statusInProgress => 'प्रगति में';

  @override
  String get startGame => 'खेल शुरू करें';

  @override
  String get howToPlay => 'कैसे खेलें';

  @override
  String get medicineTaken => 'लिया';

  @override
  String get medicineSkipped => 'छोड़ा';

  @override
  String get medicineMissed => 'छूटा';

  @override
  String get offlineMode =>
      'ऑफ़लाइन — आपकी गतिविधियाँ इस डिवाइस पर सहेजी जा रही हैं।';

  @override
  String get syncing => 'अपडेट सिंक हो रहे हैं…';

  @override
  String synchronized(String time) {
    return 'अंतिम सिंक $time';
  }

  @override
  String get notSynchronizedYet => 'अभी तक सिंक नहीं हुआ';

  @override
  String get emergency => 'आपातकाल';

  @override
  String get emergencyConfirmTitle => 'मदद चाहिए?';

  @override
  String get emergencyConfirmMessage =>
      'यह आपके डॉक्टर/caretaker को तुरंत सचेत करेगा। क्या आप सुनिश्चित हैं?';

  @override
  String get emergencyConfirm => 'हाँ, अलर्ट भेजें';

  @override
  String get emergencyCancel => 'रद्द करें';

  @override
  String get emergencySent => 'मदद अलर्ट भेजा गया।';

  @override
  String get emergencySavedOffline =>
      'अलर्ट सहेजा गया। इंटरनेट उपलब्ध होने पर भेजा जाएगा।';

  @override
  String get login => 'लॉगिन';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get email => 'ईमेल';

  @override
  String get phone => 'फ़ोन';

  @override
  String get password => 'पासवर्ड';

  @override
  String get register => 'पंजीकरण';

  @override
  String get name => 'नाम';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get patients => 'रोगी';

  @override
  String get reports => 'रिपोर्ट';

  @override
  String get activities => 'गतिविधियाँ';

  @override
  String get medications => 'दवाएँ';

  @override
  String get messages => 'संदेश';

  @override
  String get emergencies => 'आपातकाल';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get pairDevice => 'डिवाइस पेयर करें';

  @override
  String get enterPairingCode => 'अपने डॉक्टर का पेयरिंग कोड दर्ज करें';

  @override
  String get pairingCode => 'पेयरिंग कोड';

  @override
  String get pair => 'पेयर करें';

  @override
  String get totalPatients => 'कुल रोगी';

  @override
  String get patientsNeedingAttention => 'ध्यान देने योग्य रोगी';

  @override
  String get recentUpdates => 'हाल के अपडेट';

  @override
  String get medicationAdherence => 'दवा अनुपालन';

  @override
  String get pendingEmergencies => 'लंबित आपातकाल';

  @override
  String get syncStatus => 'सिंक स्थिति';

  @override
  String get noDataAvailable => 'कोई डेटा उपलब्ध नहीं';

  @override
  String get insufficientData => 'अपर्याप्त डेटा';

  @override
  String get addPatient => 'रोगी जोड़ें';

  @override
  String pairingCodeLabel(String code) {
    return 'पेयरिंग कोड: $code';
  }

  @override
  String get sendMessage => 'संदेश भेजें';

  @override
  String get typeMessage => 'संदेश लिखें…';

  @override
  String get account => 'खाता';

  @override
  String get language => 'भाषा';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get accessibility => 'सुगम्यता';

  @override
  String get connectivity => 'कनेक्टिविटी';

  @override
  String get textSize => 'टेक्स्ट आकार';

  @override
  String get highReadability => 'उच्च पठनीयता';

  @override
  String get reducedAnimation => 'कम एनिमेशन';

  @override
  String get soundPreferences => 'ध्वनि';

  @override
  String pendingData(int count) {
    return 'लंबित डेटा: $count आइटम';
  }

  @override
  String get online => 'ऑनलाइन';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get noInternetSaved =>
      'कोई इंटरनेट नहीं। परिणाम सहेजे गए और स्वचालित रूप से सिंक होंगे।';

  @override
  String get assignGame => 'खेल असाइन करें';

  @override
  String get addMedication => 'दवा जोड़ें';

  @override
  String get dosage => 'खुराक';

  @override
  String get frequency => 'आवृत्ति';

  @override
  String get time => 'समय';

  @override
  String get startDate => 'प्रारंभ तिथि';

  @override
  String get endDate => 'समाप्ति तिथि';

  @override
  String get acknowledge => 'स्वीकार करें';

  @override
  String get doctorLogin => 'डॉक्टर / Caretaker लॉगिन';

  @override
  String get patientSetup => 'रोगी सेटअप';

  @override
  String get iAmDoctor => 'मैं डॉक्टर / Caretaker हूँ';

  @override
  String get iAmPatient => 'मैं रोगी हूँ';

  @override
  String get welcomeSubtitle => 'ऑफ़लाइन काम करने वाली देखभाल';

  @override
  String get gameMemoryCards => 'स्मृति कार्ड';

  @override
  String get gameMemoryCardsDesc => 'कार्डों की जोड़ियाँ याद करें';

  @override
  String get gameAttentionFind => 'लक्ष्य खोजें';

  @override
  String get gameAttentionFindDesc =>
      'विचलित करने वालों में विशिष्ट वस्तुएँ खोजें';

  @override
  String get gameReactionTap => 'प्रतिक्रिया टैप';

  @override
  String get gameReactionTapDesc => 'लक्ष्य रंग दिखने पर टैप करें';

  @override
  String get gamePatternSequence => 'पैटर्न अनुक्रम';

  @override
  String get gamePatternSequenceDesc => 'लुप्त पैटर्न तत्व पूरा करें';

  @override
  String get gameVisualMatch => 'दृश्य मिलान';

  @override
  String get gameVisualMatchDesc => 'आकार दिशा से मिलाएँ';

  @override
  String get gameLanguageCategory => 'शब्द श्रेणियाँ';

  @override
  String get gameLanguageCategoryDesc => 'शब्दों को श्रेणियों में रखें';

  @override
  String get gameExecutiveSort => 'नियमों से क्रमबद्ध';

  @override
  String get gameExecutiveSortDesc => 'बदलते नियमों से वस्तुएँ क्रमबद्ध करें';

  @override
  String get purpose => 'उद्देश्य';

  @override
  String get whatToDo => 'क्या करें';

  @override
  String get rules => 'नियम';

  @override
  String get example => 'उदाहरण';

  @override
  String get howItEnds => 'समाप्ति';

  @override
  String get score => 'स्कोर';

  @override
  String get accuracy => 'सटीकता';

  @override
  String get duration => 'अवधि';

  @override
  String get finish => 'समाप्त';

  @override
  String get tryAgain => 'पुनः प्रयास';

  @override
  String get back => 'वापस';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get memory => 'स्मृति';

  @override
  String get attention => 'ध्यान';

  @override
  String get reaction => 'प्रतिक्रिया';

  @override
  String get pattern => 'पैटर्न';

  @override
  String get visual => 'दृश्य/स्थानिक';

  @override
  String get language_dim => 'भाषा';

  @override
  String get executive => 'कार्यकारी';

  @override
  String get activityAdherence => 'गतिविधि अनुपालन';

  @override
  String get weeklyTrend => 'साप्ताहिक प्रवृत्ति';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिंदी';

  @override
  String get bengali => 'বাংলা';

  @override
  String get sosButton => 'SOS';

  @override
  String get more => 'और';

  @override
  String get paired => 'पेयर हो चुका';

  @override
  String get notPaired => 'अभी पेयर नहीं';

  @override
  String weekLabel(int n) {
    return 'सप्ताह $n';
  }

  @override
  String get recentlyCompletedGames => 'हाल में पूरे हुए खेल';

  @override
  String get pendingActivities => 'लंबित गतिविधियाँ';

  @override
  String get findLabel => 'खोजें';

  @override
  String roundOf(int current, int total) {
    return 'राउंड $current / $total';
  }

  @override
  String get waitForGreen => 'हरे रंग की प्रतीक्षा करें…';

  @override
  String get tapNow => 'अभी टैप करें!';

  @override
  String get tooEarly => 'बहुत जल्दी! हरे रंग की प्रतीक्षा करें।';

  @override
  String get evenLeftOddRight => 'सम ←  → विषम';

  @override
  String get sortLeft => 'बाएँ';

  @override
  String get sortRight => 'दाएँ';

  @override
  String get categoryFruits => 'फल';

  @override
  String get categoryAnimals => 'जानवर';

  @override
  String get categoryColors => 'रंग';

  @override
  String patternLabel(int current, int total) {
    return 'पैटर्न $current / $total';
  }

  @override
  String get callCaretaker => 'caretaker को कॉल करें';

  @override
  String get helpMemoryPurpose => 'वस्तुओं की जगह याद रखने का अभ्यास।';

  @override
  String get helpMemoryWhat => 'कार्ड टैप करके पलटें। जोड़ियाँ मिलाएँ।';

  @override
  String get helpMemoryRules => 'एक समय में दो कार्ड खुले रह सकते हैं।';

  @override
  String get helpMemoryExample => 'एक तारा दिखे तो दूसरा तारा खोजें।';

  @override
  String get helpMemoryEnds => 'सभी जोड़ियाँ मिलने पर गतिविधि समाप्त।';

  @override
  String get helpAttentionPurpose =>
      'ध्यान भटकाने वाली वस्तुओं में लक्ष्य खोजें।';

  @override
  String get helpAttentionWhat => 'ऊपर दिखाए गए सभी लक्ष्य टैप करें।';

  @override
  String get helpAttentionRules => 'गलत वस्तुएँ न टैप करें।';

  @override
  String get helpAttentionExample => 'लक्ष्य वृत्त हो तो केवल वृत्त टैप करें।';

  @override
  String get helpAttentionEnds => 'सभी लक्ष्य मिलने पर समाप्त।';

  @override
  String get helpReactionPurpose =>
      'दृश्य संकेत पर कितनी जल्दी प्रतिक्रिया दें।';

  @override
  String get helpReactionWhat => 'वृत्त हरा होने पर जितनी जल्दी हो टैप करें।';

  @override
  String get helpReactionRules => 'हरे से पहले टैप न करें। 5 राउंड पूरे करें।';

  @override
  String get helpReactionExample => 'धूसर वृत्त, प्रतीक्षा, फिर हरा — टैप।';

  @override
  String get helpReactionEnds => '5 सफल टैप के बाद समय सहेजे जाते हैं।';

  @override
  String get helpPatternPurpose => 'अनुक्रम का अगला तत्व पहचानें।';

  @override
  String get helpPatternWhat => 'पैटर्न देखकर लुप्त भाग चुनें।';

  @override
  String get helpPatternRules => 'पैटर्न पूरा करने वाला विकल्प चुनें।';

  @override
  String get helpPatternExample => 'लाल, नीला, लाल, नीला — अगला लाल।';

  @override
  String get helpPatternEnds => '5 पैटर्न पूरे करें।';

  @override
  String get helpVisualPurpose => 'आकृतियों को दिशा से मिलाएँ।';

  @override
  String get helpVisualWhat => 'लक्ष्य जैसी दिशा वाली आकृति चुनें।';

  @override
  String get helpVisualRules => 'प्रत्येक राउंड में एक सही विकल्प।';

  @override
  String get helpVisualExample => 'ऊपर तीर का मिलान ऊपर तीर से।';

  @override
  String get helpVisualEnds => '5 राउंड पूरे करें।';

  @override
  String get helpLanguagePurpose => 'शब्दों को श्रेणियों में रखना।';

  @override
  String get helpLanguageWhat => 'शब्द पढ़ें और सही श्रेणी टैप करें।';

  @override
  String get helpLanguageRules => 'फल, जानवर या रंग चुनें।';

  @override
  String get helpLanguageExample => 'सेब फलों में आता है।';

  @override
  String get helpLanguageEnds => '6 शब्द छाँटें।';

  @override
  String get helpExecutivePurpose => 'नियम से वस्तुओं को छाँटना।';

  @override
  String get helpExecutiveWhat => 'सम बाएँ, विषम दाएँ।';

  @override
  String get helpExecutiveRules => 'सम संख्या बाएँ, विषम दाएँ।';

  @override
  String get helpExecutiveExample => '4 बाएँ, 7 दाएँ।';

  @override
  String get helpExecutiveEnds => '8 संख्याएँ छाँटें।';
}
