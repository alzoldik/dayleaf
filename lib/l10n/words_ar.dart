// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'words.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class WordsAr extends Words {
  WordsAr([String locale = 'ar']) : super(locale);

  @override
  String get close => 'إغلاق';

  @override
  String get back => 'رجوع';

  @override
  String get save => 'حفظ';

  @override
  String get next => 'التالي';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة';

  @override
  String get delete => 'حذف';

  @override
  String get keepIt => 'لا تحذفه';

  @override
  String get remove => 'إزالة';

  @override
  String get hide => 'إخفاء';

  @override
  String get add => 'أضف';

  @override
  String get change => 'عدّل';

  @override
  String get language => 'اللغة';

  @override
  String viewName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'month': 'الشهر',
      'week': 'الأسبوع',
      'day': 'اليوم',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekTitle(String number) {
    return 'الأسبوع $number';
  }

  @override
  String get customizePages => 'خصّص الأوراق';

  @override
  String get decoratePage => 'زيّن هذه الورقة';

  @override
  String get addEvent => 'أضف موعدًا';

  @override
  String get backToToday => 'العودة إلى اليوم';

  @override
  String get nothingPlanned => 'لا شيء هنا بعد. أضف موعدًا';

  @override
  String get changeNotSaved => 'تعذّر حفظ هذا التغيير على جهازك.';

  @override
  String get everyWeek => 'كل أسبوع';

  @override
  String get planHint => 'ما الخطة؟';

  @override
  String get placeHint => 'أين؟ يمكنك تركه فارغًا';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String hourOf(String label) {
    return '$label، الساعة';
  }

  @override
  String minutesOf(String label) {
    return '$label، الدقائق';
  }

  @override
  String halfOf(String label, String half) {
    return '$label، $half';
  }

  @override
  String get later => 'وقت لاحق';

  @override
  String get earlier => 'وقت أسبق';

  @override
  String tintName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'leaf': 'أخضر',
      'sky': 'أزرق',
      'plum': 'بنفسجي',
      'clay': 'أحمر',
      'sun': 'أصفر',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get addToDay => 'أضف إلى اليوم';

  @override
  String get somethingNice => 'شيء جميل';

  @override
  String deleteEventTitle(String title) {
    return 'حذف «$title»؟';
  }

  @override
  String get deleteEveryWeek => 'سيُحذف من كل الأسابيع.';

  @override
  String get deleteOnce => 'سيُحذف من هذا اليوم نهائيًا.';

  @override
  String get helloTitle => 'ورقة لكل يوم';

  @override
  String get helloBody =>
      'تقويم ورقي تقطع أوراقه وترسم عليها وتزيّنها.\nاختر تقويمك.';

  @override
  String get start => 'ابدأ';

  @override
  String get skip => 'تخطي';

  @override
  String get tearTitle => 'انتهى الأمس';

  @override
  String get tearBody => 'هيا، اقطع ورقته.';

  @override
  String get tearForMe => 'اقطعها لي';

  @override
  String get tornTitle => 'أهلًا باليوم';

  @override
  String get tornBody => 'اسحب لأسفل إذا أردت استعادة ورقة.';

  @override
  String get yoursTitle => 'زيّنها بطريقتك';

  @override
  String get yoursBody => 'المس الورقة لتضيف ملصقًا.';

  @override
  String get paperTitle => 'اختر لون ورقك';

  @override
  String get paperBody => 'يمكنك تغييره في أي وقت.';

  @override
  String get openCalendar => 'افتح تقويمي';

  @override
  String partOf(String part, String count) {
    return 'الجزء $part من $count';
  }

  @override
  String stepOf(String step, String count) {
    return 'الخطوة $step من $count';
  }

  @override
  String colorName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'rice': 'عاجي',
      'petal': 'وردي',
      'mist': 'ضبابي',
      'moss': 'زيتوني',
      'butter': 'زبدي',
      'lilac': 'ليلكي',
      'night': 'ليلي',
      'violet': 'بنفسجي',
      'blood': 'قرمزي',
      'midnight': 'كحلي',
      'graveyard': 'طحلبي',
      'amber': 'عنبري',
      'ash': 'رمادي',
      'parchment': 'عتيق',
      'chalk': 'طباشيري',
      'rust': 'صدئ',
      'blueprint': 'هندسي',
      'army': 'زيتي',
      'kraft': 'كرافت',
      'steel': 'فولاذي',
      'carbon': 'كربوني',
      'newsprint': 'جرائد',
      'rosewater': 'ماء الورد',
      'seaside': 'بحري',
      'pistachio': 'فستقي',
      'saffron': 'زعفراني',
      'mulberry': 'توتي',
      'indigo': 'نيلي',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String paperNamed(String color) {
    return 'ورق $color';
  }

  @override
  String paperName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'plain': 'سادة',
      'ruled': 'مسطّر',
      'dotted': 'منقّط',
      'squared': 'مربعات',
      'frame': 'إطار',
      'webs': 'خيوط العنكبوت',
      'starlight': 'ضوء النجوم',
      'damask': 'دمشقي',
      'graph': 'بياني',
      'logbook': 'سجل',
      'pegboard': 'مثقّب',
      'isometric': 'مجسّم',
      'almanac': 'نتيجة',
      'ledger': 'دفتر',
      'patchwork': 'خيامية',
      'copybook': 'كراسة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String partName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'number': 'التاريخ',
      'weekday': 'اليوم',
      'month': 'الشهر',
      'year': 'السنة',
      'weather': 'الطقس',
      'sunrise': 'الشروق',
      'sunset': 'الغروب',
      'art': 'الرسمة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get calendar => 'التقويم';

  @override
  String calendarName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'garden': 'الجنينة',
      'dracula': 'دراكولا',
      'workshop': 'الورشة',
      'oldtime': 'نتيجة زمان',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get colour => 'اللون';

  @override
  String get paper => 'الورق';

  @override
  String get layout => 'الترتيب';

  @override
  String get stepBefore => 'الخطوة السابقة';

  @override
  String get showIntroAgain => 'شاهد المقدمة مرة أخرى';

  @override
  String get pullHint => 'اسحب لأعلى لتقطع، ولأسفل لتعود';

  @override
  String sampleOf(String name, String value) {
    return '$name: $value';
  }

  @override
  String get writeOtherWay => 'اكتبه بشكل آخر';

  @override
  String get startOver => 'ابدأ من جديد';

  @override
  String get nextPage => 'الورقة التالية';

  @override
  String get pageBefore => 'الورقة السابقة';

  @override
  String get leaveTitle => 'الخروج دون حفظ؟';

  @override
  String get leaveBody => 'ستفقد ما أضفته إلى هذه الورقة.';

  @override
  String get leave => 'خروج';

  @override
  String get keepDecorating => 'أكمل التزيين';

  @override
  String get savePage => 'احفظ الورقة';

  @override
  String toolName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'text': 'نص',
      'stickers': 'ملصقات',
      'washi': 'شرائط',
      'draw': 'رسم',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get writeSomething => 'اكتب شيئًا';

  @override
  String get drawHint => 'ارسم على الورقة بإصبعك';

  @override
  String brushName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'thin': 'فرشاة رفيعة',
      'medium': 'فرشاة متوسطة',
      'thick': 'فرشاة عريضة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get eraser => 'ممحاة';

  @override
  String inkName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'ink': 'أسود',
      'red': 'أحمر',
      'orange': 'برتقالي',
      'yellow': 'أصفر',
      'green': 'أخضر',
      'mint': 'نعناعي',
      'teal': 'أزرق مخضر',
      'blue': 'أزرق',
      'sky': 'سماوي',
      'navy': 'كحلي',
      'purple': 'بنفسجي',
      'lilac': 'ليلكي',
      'pink': 'وردي',
      'blush': 'وردي فاتح',
      'brown': 'بني',
      'white': 'أبيض',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get makeSticker => 'اصنع ملصقًا';

  @override
  String get yourSticker => 'ملصقك';

  @override
  String stickerName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'leaf': 'ملصق ورقة شجر',
      'sun': 'ملصق شمس',
      'coffee': 'ملصق قهوة',
      'heart': 'ملصق قلب',
      'strawberry': 'ملصق فراولة',
      'plane': 'ملصق طائرة',
      'cake': 'ملصق كعكة',
      'flower': 'ملصق زهرة',
      'camera': 'ملصق كاميرا',
      'cloud': 'ملصق سحابة',
      'gift': 'ملصق هدية',
      'star': 'ملصق نجمة',
      'bat': 'ملصق خفاش',
      'fangs': 'ملصق أنياب',
      'skull': 'ملصق جمجمة',
      'pumpkin': 'ملصق يقطينة',
      'rose': 'ملصق وردة',
      'raven': 'ملصق غراب',
      'potion': 'ملصق جرعة سحرية',
      'coffin': 'ملصق تابوت',
      'candle': 'ملصق شمعة',
      'ghost': 'ملصق شبح',
      'spider': 'ملصق عنكبوت',
      'goblet': 'ملصق كأس',
      'motorbike': 'ملصق دراجة نارية',
      'gamepad': 'ملصق ذراع ألعاب',
      'dumbbell': 'ملصق أثقال',
      'football': 'ملصق كرة قدم',
      'flame': 'ملصق لهب',
      'helmet': 'ملصق خوذة',
      'trophy': 'ملصق كأس بطولة',
      'gear': 'ملصق ترس',
      'headphones': 'ملصق سماعات',
      'glove': 'ملصق قفاز ملاكمة',
      'compass': 'ملصق بوصلة',
      'bolt': 'ملصق برق',
      'radio': 'ملصق راديو',
      'tea': 'ملصق شاي',
      'tram': 'ملصق ترام',
      'tarboosh': 'ملصق طربوش',
      'cassette': 'ملصق شريط كاسيت',
      'oud': 'ملصق عود',
      'gramophone': 'ملصق جرامافون',
      'telephone': 'ملصق هاتف',
      'kanaka': 'ملصق كنكة قهوة',
      'lantern': 'ملصق فانوس',
      'felucca': 'ملصق مركب شراعي',
      'television': 'ملصق تلفاز',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tapeHint => 'المس شريطًا لتضيفه، أو اسحب إصبعك على الورقة';

  @override
  String get makeTape => 'اصنع شريطًا';

  @override
  String get yourTape => 'شريطك';

  @override
  String tapeName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'gingham': 'شريط مربعات',
      'confetti': 'شريط قصاصات',
      'fern': 'شريط سرخس',
      'waves': 'شريط أمواج',
      'citrus': 'شريط برتقال',
      'stripes': 'شريط خطوط',
      'dots': 'شريط نقاط',
      'kraft': 'شريط كرافت',
      'velvet': 'شريط مخمل',
      'web': 'شريط خيوط العنكبوت',
      'bats': 'شريط خفافيش',
      'chains': 'شريط سلاسل',
      'drips': 'شريط قطرات',
      'bones': 'شريط عظام',
      'moons': 'شريط أقمار',
      'thorns': 'شريط أشواك',
      'hazard': 'شريط تحذير',
      'camo': 'شريط مموّه',
      'carbon': 'شريط كربون',
      'ruler': 'شريط مسطرة',
      'plate': 'شريط معدن',
      'denim': 'شريط جينز',
      'strap': 'شريط حزام',
      'race': 'شريط سباق',
      'tentmaker': 'شريط خيامية',
      'news': 'شريط جريدة',
      'ticket': 'شريط تذاكر',
      'film': 'شريط فيلم',
      'tiles': 'شريط بلاط',
      'kilim': 'شريط كليم',
      'airmail': 'شريط بريد جوي',
      'lattice': 'شريط مشربية',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get removeFromListTitle => 'إزالته من قائمتك؟';

  @override
  String get removeFromListBody => 'سيبقى على الأوراق التي وضعته عليها.';

  @override
  String pageToDecorate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عليها $count قطعة',
      many: 'عليها $count قطعة',
      few: 'عليها $count قطع',
      two: 'عليها قطعتان',
      one: 'عليها قطعة واحدة',
      zero: 'لا شيء عليها بعد',
    );
    return 'ورقة للتزيين، $_temp0';
  }

  @override
  String get createSticker => 'أنشئ الملصق';

  @override
  String get stickerNotSaved => 'تعذّر حفظ الملصق.';

  @override
  String finishName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'classic': 'كلاسيكي',
      'holographic': 'لامع بألوان الطيف',
      'vintage': 'عتيق',
      'stamp': 'ختم حبر',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get didNotWork => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get nothingStandsOut =>
      'لا يظهر شيء واضح هنا. اقترب أكثر، أو ضعه أمام خلفية أبسط.';

  @override
  String get tapeCutter => 'قاطع الشريط. اسحب لتحركه، وبإصبعين غيّر حجمه';

  @override
  String get cuttingOut => 'جارٍ القص…';

  @override
  String get tapeCameraHint => 'اسحب لتحركه، وبإصبعين غيّر حجمه وميله';

  @override
  String get stickerCameraHint => 'ضع شيئًا واحدًا داخل الإطار';

  @override
  String get choosePhoto => 'اختر صورة';

  @override
  String get takeTape => 'قص الشريط';

  @override
  String get takePhoto => 'التقط صورة';

  @override
  String get backToCamera => 'العودة إلى الكاميرا';

  @override
  String get turnCamera => 'اقلب الكاميرا';

  @override
  String get findPattern => 'ابحث عن نقشة لشريطك.';

  @override
  String get findSubject => 'ابحث عن شيء لملصقك.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get useWholePhoto => 'استخدم الصورة كاملة';

  @override
  String photoTrouble(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'cameraDenied': 'لا يملك Dayleaf إذن استخدام الكاميرا. يمكنك السماح بذلك من الإعدادات.',
      'photosDenied':
          'لا يملك Dayleaf إذن رؤية صورك. يمكنك السماح بذلك من الإعدادات.',
      'cameraClosed': 'لم تفتح الكاميرا. جرّب صورة من مكتبتك.',
      'cameraNotReady': 'لم تكن الكاميرا جاهزة. حاول مرة أخرى.',
      'notOpened': 'تعذّر فتح هذه الصورة. جرّب صورة أخرى.',
      'tooOld': 'يحتاج القص إلى iOS 17 أو أحدث.',
      'cutFailed': 'تعذّر على الهاتف قص هذا الشيء.',
      'noCutting': 'هذا الهاتف لا يدعم قص الصور بعد.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tickOff(String title) {
    return 'علّم على $title كمنتهٍ';
  }

  @override
  String readyTask(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'gym': 'جيم',
      'walk': 'مشي',
      'run': 'جري',
      'stretch': 'تمارين إطالة',
      'doctor': 'دكتور',
      'meeting': 'اجتماع',
      'study': 'مذاكرة',
      'focus': 'وقت تركيز',
      'mail': 'الرد على البريد',
      'lesson': 'درس',
      'groceries': 'مشتريات البيت',
      'cleaning': 'ترتيب البيت',
      'laundry': 'غسيل',
      'cooking': 'طبخ',
      'bills': 'دفع الفواتير',
      'callFamily': 'مكالمة الأهل',
      'coffee': 'قهوة مع صديق',
      'dinner': 'عشاء بالخارج',
      'visit': 'زيارة',
      'birthday': 'عيد ميلاد',
      'reading': 'قراءة',
      'film': 'فيلم',
      'haircut': 'قص الشعر',
      'hobby': 'هواية',
      'rest': 'راحة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String groupName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'yours': 'لك',
      'health': 'صحة',
      'work': 'عمل',
      'home': 'البيت',
      'people': 'الناس',
      'me': 'لنفسي',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get remindMe => 'ذكّرني';

  @override
  String remindName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'now': 'في موعده',
      'ten': 'قبلها ١٠ دقائق',
      'hour': 'قبلها بساعة',
      'off': 'بدون',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String remindBody(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'now': 'حان الموعد، هيا بنا 🍂',
      'ten': 'بعد ١٠ دقائق 🍂',
      'hour': 'بعد ساعة 🍂',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get remindDone => 'تم';

  @override
  String get remindLater => 'ذكّرني بعد ١٠ دقائق';

  @override
  String get remindersOff =>
      'إشعارات Dayleaf مغلقة. يمكنك السماح بها من الإعدادات.';

  @override
  String get reminderFailed => 'لم يقبل الهاتف التذكير، لكن موعدك محفوظ.';

  @override
  String get reminderPast => 'فات هذا الوقت، لذلك لن يصلك تذكير.';

  @override
  String get reminderNextWeek =>
      'فات هذا الوقت اليوم. سيصلك أول تذكير الأسبوع القادم.';

  @override
  String lettersName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'brush': 'خط اليد',
      'serif': 'خط الرقعة',
      'round': 'مستدير',
      'poster': 'ملصق حائط',
      'gothic': 'قوطي',
      'heavy': 'عريض',
      'press': 'مطبعي',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lookName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'plain': 'عادي',
      'outline': 'بحدّ',
      'sticker': 'ملصق',
      'tape': 'على شريط',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get lettersColour => 'الحروف';

  @override
  String edgeColour(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'outline': 'الحدّ',
      'sticker': 'الحافة',
      'tape': 'الشريط',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get anyColour => 'أي لون';

  @override
  String get colourTone => 'درجة اللون';

  @override
  String get colourLight => 'الفاتح والغامق';

  @override
  String get useColour => 'استخدمه';

  @override
  String get doneWriting => 'تم';
}
