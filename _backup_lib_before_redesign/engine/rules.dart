/// Keyword/pattern rules for scam scripts in English, Roman Urdu, Urdu, Hindi and Arabic.
/// Each rule fires at most once per scan; every match is highlighted.
class Rule {
  final String id;
  final String category;
  final int weight;
  final List<RegExp> patterns;
  const Rule(this.id, this.category, this.weight, this.patterns);
}

RegExp _r(String p) => RegExp(p, caseSensitive: false, unicode: true);

final List<Rule> textRules = [
  Rule('otp', 'secret', 35, [
    _r(r'\botp\b'),
    _r(r'one[\s-]?time[\s-]?(pass(word|code)?|pin)'),
    _r(r'\bverification\s*code\b'),
    _r(r'\bcode\s+(mujhe|hamein|me|us)\s+(bata|bhej|send|share|forward|de)\w*'),
    _r(
      r'\bcode\s*(bata|bhej|send|share|forward|de\s?d|dein|dain|day|batain|batayen|bataen)\w*',
    ),
    _r(
      r'\b(bata|bhej|send|share|tell|forward)\w*\s+(me\s+|us\s+|mujhe\s+|hamein\s+)?(the\s+|wo\s+|woh\s+|ye\s+)?code\b',
    ),
    _r(r'او\s?ٹی\s?پی'),
    _r(r'کوڈ'),
    _r(r'ओटीपी'),
    _r(r'कोड'),
    _r(r'رمز\s?(التحقق|التفعيل)'),
  ]),
  Rule('pin', 'secret', 35, [
    _r(r'\b(atm\s*|m)?pin\b'),
    _r(r'\bpass\s?word\b'),
    _r(r'\bcvv\b'),
    _r(r'\bcard\s*(number|no\.?|details)\b'),
    _r(r'پن\s?(کوڈ|نمبر)'),
    _r(r'پاس\s?ورڈ'),
    _r(r'पिन'),
    _r(r'पासवर्ड'),
    _r(r'(كلمة\s?(السر|المرور)|الرقم\s?السري)'),
  ]),
  Rule('wa_hijack', 'secret', 30, [
    _r(r'\bwhats\s?app\s*(code|verification)'),
    _r(r'\b(6|six)[\s-]?digit\s*code'),
    _r(r'\bcode\b.{0,30}\b(galti|ghalti|mistake|wrong)'),
  ]),
  Rule('prize', 'bait', 30, [
    _r(r'\b(you\s+(have\s+)?won|winner|prize|lottery|jackpot|lucky\s*draw)\b'),
    _r(r'\bcongratulations\b.{0,60}\b(won|winner|selected|prize|reward)'),
    _r(r'\b(inaam|inam|jeeto\s*pakistan|jeet\s*gaye|jeet\s*gay)\w*'),
    _r(r'\b(naam|name|number)\s+(nikla|nikal|select)\w*'),
    _r(r'انعام'),
    _r(r'لاٹری'),
    _r(r'(इनाम|लॉटरी|जीत\s?गए)'),
    _r(r'(ربحت|جائزة|يانصيب)'),
  ]),
  Rule('urgency', 'pressure', 15, [
    _r(
      r'\b(urgent(ly)?|immediately|right\s*now|asap|last\s*chance|final\s*(notice|warning)|expir(e|es|ed|ing))\b',
    ),
    _r(r'\bwithin\s*\d+\s*(hours?|hrs?|minutes?|mins?)\b'),
    _r(r'\b(foran|fauran|fori|fouri|jaldi|jald\s*az\s*jald)\b'),
    _r(r'\b\d+\s*(ghant[ey]|ghanton)\b'),
    _r(r'(فوری|فوراً|جلدی)'),
    _r(r'(तुरंत|जल्दी)'),
    _r(r'(عاجل|فورا)'),
  ]),
  Rule('block', 'pressure', 20, [
    _r(r'\b(blocked|suspend(ed)?|deactivat\w*|disabled|frozen|terminated)\b'),
    _r(r'\b(will\s*be|has\s*been)\s*(block|close|band)\w*'),
    _r(
      r'\b(band|block)\s*(ho|kar|kr)\s*(jaye|jaega|jayega|jae|di|diya|dia)\w*',
    ),
    _r(r'(سم|اکاؤنٹ|اکاونٹ|نمبر).{0,15}بند'),
    _r(r'(ब्लॉक|बंद\s?हो)'),
    _r(r'(حظر|إيقاف|تعليق)'),
  ]),
  Rule('payment', 'money', 25, [
    _r(
      r'\b(send|transfer|deposit|pay)\s+(rs\.?|pkr|money|amount|the\s*fee|\d)',
    ),
    _r(
      r'\b(processing|registration|delivery|clearance|tax|customs?|advance|security|verification|unlock)\s*(fee|fees|charges?)\b',
    ),
    _r(
      r'\b(paise|pese|paisay|raqam|rakam|fee|fees)\s+(bhej|jama|transfer|send|de\b|den\b|dein\b)\w*',
    ),
    _r(r'\bjama\s*(karwa|krwa|karw|kar\s*wa)\w*'),
    _r(r'\bbhej\s*(dein|den|do|dain)\b'),
    _r(r'رقم.{0,10}(بھیج|جمع)'),
    _r(r'فیس'),
    _r(r'(पैसे.{0,10}(भेज|जमा)|फीस)'),
    _r(r'(رسوم|حوّل|تحويل)'),
  ]),
  Rule('govt', 'authority', 20, [
    _r(r'\b(bisp|ehs?aas|benazir|kafalat|rashan|ration)\b'),
    _r(
      r'\b(pm|prime\s*minister|govt|government)\s*(package|scheme|relief|program|grant|imdad)\b',
    ),
    _r(r'(بی\s?آئی\s?ایس\s?پی|احساس|بینظیر|کفالت|راشن)'),
    _r(r'(सरकारी\s?योजना|पीएम\s?योजना)'),
  ]),
  Rule('job', 'money', 20, [
    _r(
      r'\b(work\s*from\s*home|part[\s-]?time\s*(job|work)|online\s*(job|earning|work|kamai)|data\s*entry|typing\s*job|easy\s*money)\b',
    ),
    _r(r'\b(earn|kamay\w*|kamaye\w*)\s+(rs\.?|pkr|\$|daily|roz|\d)'),
    _r(r'\b(daily|roz(ana)?)\s*(income|earning|profit|kamai|\d)'),
    _r(r'\bghar\s*(baith|beth)\w*'),
    _r(r'\blike\s+(videos?|posts?|karein|karen)\b'),
    _r(r'(گھر\s?بیٹھے|آن\s?لائن\s?(کام|جاب)|کمائی)'),
    _r(r'(घर\s?बैठे|ऑनलाइन\s?(काम|जॉब)|कमाई)'),
    _r(r'(العمل\s?من\s?المنزل|ربح\s?يومي)'),
  ]),
  Rule('relative', 'emotion', 30, [
    _r(r'\b(my|mera|meri|mere)\s+(new|naya|nya|naye)\s+(number|no\.?)\b'),
    _r(r'\b(ye|yeh|this\s+is)\s+(mera|my)\s+(naya|nya|new)\b'),
    _r(
      r'\b(ammi|abbu|amma|abba|mama|papa|beta|bhai|baji|mom|dad|son)\b.{0,60}\b(help|madad|urgent|jaldi|foran|paise|money|bhej)\b',
    ),
    _r(r'\b(accident|hospital|emergency)\b'),
    _r(r'\b(phone|mobile)\s*(kharab|kho|kho\s*gaya|lost|broken|chori)\w*'),
    _r(r'(حادثہ|ہسپتال|نیا\s?نمبر)'),
    _r(r'(दुर्घटना|अस्पताल|नया\s?नंबर)'),
    _r(r'(حادث|مستشفى|رقمي\s?الجديد)'),
  ]),
  Rule('courier', 'pretext', 15, [
    _r(
      r'\b(parcel|courier|shipment|customs|delivery\s*(failed|attempt|pending|unsuccessful)|address\s*(update|incomplete|confirm\w*|incorrect))\b',
    ),
    _r(r'(پارسل|کسٹم|کوریئر)'),
    _r(r'(पार्सल|कूरियर)'),
    _r(r'(طرد|شحنة|الجمارك)'),
  ]),
  Rule('authority', 'authority', 25, [
    _r(
      r'\b(fia|nccia|police|legal\s*action|warrant|court|fir|arrest(ed)?|jail|cyber\s*crime)\b',
    ),
    _r(r'\bcase\s*(file|darj|register)\w*'),
    _r(r'(ایف\s?آئی\s?اے|پولیس|مقدمہ|قانونی\s?کارروائی|عدالت|گرفتار)'),
    _r(r'(पुलिस|कानूनी\s?कार्रवाई|गिरफ्तार)'),
    _r(r'(الشرطة|إجراء\s?قانوني|المحكمة)'),
  ]),
  Rule('remote', 'secret', 30, [
    _r(
      r'\b(any\s?desk|team\s?viewer|quick\s?support|rust\s?desk|remote\s*access)\b',
    ),
    _r(r'\bscreen\s*shar\w*'),
    _r(r'\.apk\b'),
    _r(r'\b(download|install)\s+(this|the|ye|yeh|our|hamari)?\s*app\b'),
  ]),
  Rule('crypto', 'money', 25, [
    _r(r'\b(bitcoin|btc|crypto|usdt|binance|forex|trading\s*signals?)\b'),
    _r(
      r'\b(double\s*(your|ho|kar)|guaranteed\s*(profit|return|income)|investment\s*(plan|scheme))\b',
    ),
    _r(r'\b\d{2,3}\s*%\s*(profit|return|munafa)'),
    _r(r'\bmunafa\b'),
    _r(r'(منافع|سرمایہ\s?کاری)'),
    _r(r'(मुनाफा|निवेश)'),
    _r(r'(استثمار|أرباح)'),
  ]),
  Rule('wrong_transfer', 'money', 25, [
    _r(r'\b(galti|ghalti|ghalati|galati)\s*(se|say|sy)\b'),
    _r(r'\bby\s*mistake\b'),
    _r(r'\b(wrong|ghalat|galat)\s*(number|account)\b'),
    _r(r'\b(wapas|wapis|return)\s*(kar|kr|bhej|send)\w*'),
    _r(r'(غلطی\s?سے|واپس\s?(کر|بھیج))'),
    _r(r'(गलती\s?से|वापस\s?कर)'),
    _r(r'(بالخطأ|أرجع)'),
  ]),
  Rule('kyc', 'pretext', 20, [
    _r(r'\b(kyc|biometric|re-?verif\w*)\b'),
    _r(r'\bverify\s*(your)?\s*(account|identity|details|wallet)\b'),
    _r(r'\bupdate\s*(your)?\s*(details|info|information|account|cnic)\b'),
    _r(r'\bcnic\b'),
    _r(r'(شناختی\s?کارڈ|بائیو\s?میٹرک|تصدیق)'),
    _r(r'(केवाईसी|सत्यापन)'),
    _r(r'(تحديث\s?بيانات|توثيق)'),
  ]),
  Rule('personal', 'secret', 20, [
    _r(r"\b(date\s*of\s*birth|mother'?s?\s*name|maiden\s*name)\b"),
    _r(r'\b(cnic|id\s*card|bank\s*account|account)\s*(number|no\.?)\b'),
    _r(r'(والدہ\s?کا\s?نام|تاریخ\s?پیدائش)'),
  ]),
  Rule('bait', 'bait', 10, [
    _r(r'\b(free|gift|bonus|reward|cashback|claim)\b'),
    _r(r'\b(muft|tohfa)\b'),
    _r(r'(مفت|تحفہ|بونس)'),
    _r(r'(मुफ्त|उपहार)'),
    _r(r'(مجاني|هدية)'),
  ]),
  // Negative weights: signals that real companies use.
  Rule('safety', 'safe', -25, [
    _r(r"\b(do\s*not|don'?t|never)\s+(share|disclose|tell)\b"),
    _r(r'\bnever\s+(ask|call)\w*'),
    _r(
      r'\b(kisi|kisi\s*ko\s*bhi)\s*(ko\s*)?(bhi\s*)?(na|mat)\s*(bata|share)\w*',
    ),
    _r(r'کسی\s?(کو|سے).{0,15}(نہ|مت)'),
    _r(r'(किसी\s?को\s?न|शेयर\s?न\s?करें)'),
    _r(r'لا\s?تشارك'),
  ]),
  Rule('otp_delivery', 'safe', -20, [
    _r(r'\b(otp|code|pin)\s*(is|:|hai)\s*\d{4,8}\b'),
    _r(r'\b\d{4,8}\s*(is\s*your|is\s*the)\s*(otp|code|verification)'),
  ]),
];
