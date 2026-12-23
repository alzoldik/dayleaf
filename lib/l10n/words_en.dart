// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'words.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class WordsEn extends Words {
  WordsEn([String locale = 'en']) : super(locale);

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get next => 'Next';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get delete => 'Delete';

  @override
  String get keepIt => 'Keep it';

  @override
  String get remove => 'Remove';

  @override
  String get hide => 'Hide';

  @override
  String get add => 'Add';

  @override
  String get change => 'Change';

  @override
  String get language => 'Language';

  @override
  String viewName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'month': 'Month',
      'week': 'Week',
      'day': 'Day',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekTitle(String number) {
    return 'Week $number';
  }

  @override
  String get customizePages => 'Customize pages';

  @override
  String get decoratePage => 'Decorate this page';

  @override
  String get addEvent => 'Add an event';

  @override
  String get backToToday => 'Back to today';

  @override
  String get nothingPlanned => 'Nothing planned. Add something';

  @override
  String get changeNotSaved => 'This change could not be saved on your device.';

  @override
  String get everyWeek => 'Every week';

  @override
  String get planHint => 'What is planned?';

  @override
  String get placeHint => 'Where? You can skip this';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String hourOf(String label) {
    return '$label, hour';
  }

  @override
  String minutesOf(String label) {
    return '$label, minutes';
  }

  @override
  String halfOf(String label, String half) {
    return '$label, $half';
  }

  @override
  String get later => 'later';

  @override
  String get earlier => 'earlier';

  @override
  String tintName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'leaf': 'Green',
      'sky': 'Blue',
      'plum': 'Purple',
      'clay': 'Red',
      'sun': 'Yellow',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get addToDay => 'Add to day';

  @override
  String get somethingNice => 'Something nice';

  @override
  String deleteEventTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteEveryWeek => 'This removes it from every week.';

  @override
  String get deleteOnce => 'It goes from this day for good.';

  @override
  String get helloTitle => 'A page for every day';

  @override
  String get helloBody =>
      'A paper calendar to tear and decorate.\nWhich one is yours?';

  @override
  String get start => 'Start';

  @override
  String get skip => 'Skip';

  @override
  String get tearTitle => 'Yesterday is done';

  @override
  String get tearBody => 'Go on, pull its page off.';

  @override
  String get tearForMe => 'Tear it for me';

  @override
  String get tornTitle => 'Hello, today';

  @override
  String get tornBody => 'Pull down if you ever want a page back.';

  @override
  String get yoursTitle => 'Make it yours';

  @override
  String get yoursBody => 'Tap the page to add a sticker.';

  @override
  String get paperTitle => 'Pick your paper';

  @override
  String get paperBody => 'You can change it any time.';

  @override
  String get openCalendar => 'Open my calendar';

  @override
  String partOf(String part, String count) {
    return 'Part $part of $count';
  }

  @override
  String stepOf(String step, String count) {
    return 'Step $step of $count';
  }

  @override
  String colorName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'rice': 'Rice',
      'petal': 'Petal',
      'mist': 'Mist',
      'moss': 'Moss',
      'butter': 'Butter',
      'lilac': 'Lilac',
      'night': 'Night',
      'violet': 'Violet',
      'blood': 'Blood',
      'midnight': 'Midnight',
      'graveyard': 'Graveyard',
      'amber': 'Amber',
      'ash': 'Ash',
      'parchment': 'Parchment',
      'chalk': 'Chalk',
      'rust': 'Rust',
      'blueprint': 'Blueprint',
      'army': 'Army',
      'kraft': 'Kraft',
      'steel': 'Steel',
      'carbon': 'Carbon',
      'newsprint': 'Newsprint',
      'rosewater': 'Rosewater',
      'seaside': 'Seaside',
      'pistachio': 'Pistachio',
      'saffron': 'Saffron',
      'mulberry': 'Mulberry',
      'indigo': 'Indigo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String paperNamed(String color) {
    return '$color paper';
  }

  @override
  String paperName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'plain': 'Plain',
      'ruled': 'Ruled',
      'dotted': 'Dotted',
      'squared': 'Squared',
      'frame': 'Frame',
      'webs': 'Webs',
      'starlight': 'Starlight',
      'damask': 'Damask',
      'graph': 'Graph',
      'logbook': 'Logbook',
      'pegboard': 'Pegboard',
      'isometric': 'Isometric',
      'almanac': 'Almanac',
      'ledger': 'Ledger',
      'patchwork': 'Patchwork',
      'copybook': 'Copybook',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String partName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'number': 'Date',
      'weekday': 'Weekday',
      'month': 'Month',
      'year': 'Year',
      'weather': 'Weather',
      'sunrise': 'Sunrise',
      'sunset': 'Sunset',
      'art': 'Drawing',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get calendar => 'Calendar';

  @override
  String calendarName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'garden': 'Garden',
      'dracula': 'Dracula',
      'workshop': 'Workshop',
      'oldtime': 'Old Times',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get colour => 'Colour';

  @override
  String get paper => 'Paper';

  @override
  String get layout => 'Layout';

  @override
  String get stepBefore => 'Step before';

  @override
  String get showIntroAgain => 'Show the introduction again';

  @override
  String get pullHint => 'Pull up to tear, pull down to go back';

  @override
  String sampleOf(String name, String value) {
    return '$name: $value';
  }

  @override
  String get writeOtherWay => 'Write it another way';

  @override
  String get startOver => 'Start over';

  @override
  String get nextPage => 'Next page';

  @override
  String get pageBefore => 'Page before';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get leaveBody => 'What you added to this page will be lost.';

  @override
  String get leave => 'Leave';

  @override
  String get keepDecorating => 'Keep decorating';

  @override
  String get savePage => 'Save page';

  @override
  String toolName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'text': 'Text',
      'stickers': 'Stickers',
      'washi': 'Washi',
      'draw': 'Draw',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get writeSomething => 'Write something';

  @override
  String get drawHint => 'Draw on the page with your finger';

  @override
  String brushName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'thin': 'Thin brush',
      'medium': 'Medium brush',
      'thick': 'Thick brush',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get eraser => 'Eraser';

  @override
  String inkName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'ink': 'Ink',
      'red': 'Red',
      'orange': 'Orange',
      'yellow': 'Yellow',
      'green': 'Green',
      'mint': 'Mint',
      'teal': 'Teal',
      'blue': 'Blue',
      'sky': 'Sky',
      'navy': 'Navy',
      'purple': 'Purple',
      'lilac': 'Lilac',
      'pink': 'Pink',
      'blush': 'Blush',
      'brown': 'Brown',
      'white': 'White',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get makeSticker => 'Make a sticker';

  @override
  String get yourSticker => 'Your sticker';

  @override
  String stickerName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'leaf': 'Leaf sticker',
      'sun': 'Sun sticker',
      'coffee': 'Coffee sticker',
      'heart': 'Heart sticker',
      'strawberry': 'Strawberry sticker',
      'plane': 'Plane sticker',
      'cake': 'Cake sticker',
      'flower': 'Flower sticker',
      'camera': 'Camera sticker',
      'cloud': 'Cloud sticker',
      'gift': 'Gift sticker',
      'star': 'Star sticker',
      'bat': 'Bat sticker',
      'fangs': 'Fangs sticker',
      'skull': 'Skull sticker',
      'pumpkin': 'Pumpkin sticker',
      'rose': 'Rose sticker',
      'raven': 'Raven sticker',
      'potion': 'Potion sticker',
      'coffin': 'Coffin sticker',
      'candle': 'Candle sticker',
      'ghost': 'Ghost sticker',
      'spider': 'Spider sticker',
      'goblet': 'Goblet sticker',
      'motorbike': 'Motorbike sticker',
      'gamepad': 'Gamepad sticker',
      'dumbbell': 'Dumbbell sticker',
      'football': 'Football sticker',
      'flame': 'Flame sticker',
      'helmet': 'Helmet sticker',
      'trophy': 'Trophy sticker',
      'gear': 'Gear sticker',
      'headphones': 'Headphones sticker',
      'glove': 'Boxing glove sticker',
      'compass': 'Compass sticker',
      'bolt': 'Lightning sticker',
      'radio': 'Radio sticker',
      'tea': 'Tea sticker',
      'tram': 'Tram sticker',
      'tarboosh': 'Tarboosh sticker',
      'cassette': 'Cassette sticker',
      'oud': 'Oud sticker',
      'gramophone': 'Gramophone sticker',
      'telephone': 'Telephone sticker',
      'kanaka': 'Coffee pot sticker',
      'lantern': 'Lantern sticker',
      'felucca': 'Felucca sticker',
      'television': 'Television sticker',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tapeHint => 'Tap a tape to add it, or drag across the page';

  @override
  String get makeTape => 'Make a tape';

  @override
  String get yourTape => 'Your tape';

  @override
  String tapeName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'gingham': 'Gingham tape',
      'confetti': 'Confetti tape',
      'fern': 'Fern tape',
      'waves': 'Waves tape',
      'citrus': 'Citrus tape',
      'stripes': 'Stripes tape',
      'dots': 'Dots tape',
      'kraft': 'Kraft tape',
      'velvet': 'Velvet tape',
      'web': 'Web tape',
      'bats': 'Bats tape',
      'chains': 'Chains tape',
      'drips': 'Drips tape',
      'bones': 'Bones tape',
      'moons': 'Moons tape',
      'thorns': 'Thorns tape',
      'hazard': 'Hazard tape',
      'camo': 'Camo tape',
      'carbon': 'Carbon tape',
      'ruler': 'Ruler tape',
      'plate': 'Metal tape',
      'denim': 'Denim tape',
      'strap': 'Strap tape',
      'race': 'Race tape',
      'tentmaker': 'Tentmaker tape',
      'news': 'News tape',
      'ticket': 'Tickets tape',
      'film': 'Film tape',
      'tiles': 'Tiles tape',
      'kilim': 'Kilim tape',
      'airmail': 'Airmail tape',
      'lattice': 'Lattice tape',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get removeFromListTitle => 'Remove from your list?';

  @override
  String get removeFromListBody => 'Pages that already show it will keep it.';

  @override
  String pageToDecorate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
      zero: 'nothing on it yet',
    );
    return 'Page to decorate, $_temp0';
  }

  @override
  String get createSticker => 'Create sticker';

  @override
  String get stickerNotSaved => 'The sticker could not be saved.';

  @override
  String finishName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'classic': 'Classic',
      'holographic': 'Holographic',
      'vintage': 'Vintage',
      'stamp': 'Ink stamp',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get didNotWork => 'That did not work. Try again.';

  @override
  String get nothingStandsOut =>
      'Nothing stands out here. Move closer, or put it on a plainer background.';

  @override
  String get tapeCutter => 'Tape cutter. Drag to move, pinch to resize';

  @override
  String get cuttingOut => 'Cutting it out…';

  @override
  String get tapeCameraHint => 'Drag to move, pinch to resize and turn';

  @override
  String get stickerCameraHint => 'Put one thing inside the frame';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get takeTape => 'Make tape';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get backToCamera => 'Back to the camera';

  @override
  String get turnCamera => 'Turn the camera around';

  @override
  String get findPattern => 'Find a pattern for your tape.';

  @override
  String get findSubject => 'Find something for your sticker.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get useWholePhoto => 'Use the whole photo';

  @override
  String photoTrouble(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'cameraDenied':
          'Dayleaf may not use the camera. You can allow it in Settings.',
      'photosDenied':
          'Dayleaf may not see your photos. You can allow it in Settings.',
      'cameraClosed': 'The camera did not open. Try a photo from your library.',
      'cameraNotReady': 'The camera was not ready. Try again.',
      'notOpened': 'This photo could not be opened. Try another one.',
      'tooOld': 'Cutting out needs iOS 17 or later.',
      'cutFailed': 'The phone could not cut this out.',
      'noCutting': 'This phone cannot cut out photos yet.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tickOff(String title) {
    return 'Tick off $title';
  }

  @override
  String readyTask(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'gym': 'Gym',
      'walk': 'Walk',
      'run': 'Run',
      'stretch': 'Stretching',
      'doctor': 'Doctor',
      'meeting': 'Meeting',
      'study': 'Study',
      'focus': 'Focus time',
      'mail': 'Answer mail',
      'lesson': 'Lesson',
      'groceries': 'Groceries',
      'cleaning': 'Tidy up',
      'laundry': 'Laundry',
      'cooking': 'Cook',
      'bills': 'Pay bills',
      'callFamily': 'Call family',
      'coffee': 'Coffee with a friend',
      'dinner': 'Dinner out',
      'visit': 'Visit',
      'birthday': 'Birthday',
      'reading': 'Read',
      'film': 'Film',
      'haircut': 'Haircut',
      'hobby': 'Hobby',
      'rest': 'Rest',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String groupName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'yours': 'Yours',
      'health': 'Health',
      'work': 'Work',
      'home': 'Home',
      'people': 'People',
      'me': 'For me',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get remindMe => 'Remind me';

  @override
  String remindName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'now': 'On time',
      'ten': '10 min before',
      'hour': '1 hour before',
      'off': 'None',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String remindBody(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'now': 'It is starting now. Off you go! 🍂',
      'ten': 'In 10 minutes 🍂',
      'hour': 'In one hour 🍂',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get remindDone => 'Done';

  @override
  String get remindLater => 'Remind me in 10 minutes';

  @override
  String get remindersOff =>
      'Reminders are turned off for Dayleaf. You can allow them in Settings.';

  @override
  String get reminderFailed =>
      'The phone did not take the reminder. Your plan is saved.';

  @override
  String get reminderPast => 'This time has passed, so no reminder will come.';

  @override
  String get reminderNextWeek =>
      'This time has passed today. The first reminder comes next week.';

  @override
  String lettersName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'brush': 'Brush',
      'serif': 'Serif',
      'round': 'Round',
      'poster': 'Poster',
      'gothic': 'Gothic',
      'heavy': 'Heavy',
      'press': 'Letterpress',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lookName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'plain': 'Plain',
      'outline': 'Outline',
      'sticker': 'Sticker',
      'tape': 'On tape',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get lettersColour => 'Letters';

  @override
  String edgeColour(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'outline': 'Outline',
      'sticker': 'Edge',
      'tape': 'Tape',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get anyColour => 'Any colour';

  @override
  String get colourTone => 'Tone';

  @override
  String get colourLight => 'Light and dark';

  @override
  String get useColour => 'Use it';

  @override
  String get doneWriting => 'Done';
}
