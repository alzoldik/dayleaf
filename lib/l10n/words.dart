import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'words_ar.dart';
import 'words_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Words
/// returned by `Words.of(context)`.
///
/// Applications need to include `Words.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/words.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Words.localizationsDelegates,
///   supportedLocales: Words.supportedLocales,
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
/// be consistent with the languages listed in the Words.supportedLocales
/// property.
abstract class Words {
  Words(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Words of(BuildContext context) {
    return Localizations.of<Words>(context, Words)!;
  }

  static const LocalizationsDelegate<Words> delegate = _WordsDelegate();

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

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

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @viewName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, month{Month} week{Week} day{Day} other{}}'**
  String viewName(String name);

  /// No description provided for @weekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {number}'**
  String weekTitle(String number);

  /// No description provided for @customizePages.
  ///
  /// In en, this message translates to:
  /// **'Customize pages'**
  String get customizePages;

  /// No description provided for @decoratePage.
  ///
  /// In en, this message translates to:
  /// **'Decorate this page'**
  String get decoratePage;

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add an event'**
  String get addEvent;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned. Add something'**
  String get nothingPlanned;

  /// No description provided for @changeNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This change could not be saved on your device.'**
  String get changeNotSaved;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @planHint.
  ///
  /// In en, this message translates to:
  /// **'What is planned?'**
  String get planHint;

  /// No description provided for @placeHint.
  ///
  /// In en, this message translates to:
  /// **'Where? You can skip this'**
  String get placeHint;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @hourOf.
  ///
  /// In en, this message translates to:
  /// **'{label}, hour'**
  String hourOf(String label);

  /// No description provided for @minutesOf.
  ///
  /// In en, this message translates to:
  /// **'{label}, minutes'**
  String minutesOf(String label);

  /// No description provided for @halfOf.
  ///
  /// In en, this message translates to:
  /// **'{label}, {half}'**
  String halfOf(String label, String half);

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'later'**
  String get later;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'earlier'**
  String get earlier;

  /// No description provided for @tintName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, leaf{Green} sky{Blue} plum{Purple} clay{Red} sun{Yellow} other{}}'**
  String tintName(String name);

  /// No description provided for @addToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to day'**
  String get addToDay;

  /// No description provided for @somethingNice.
  ///
  /// In en, this message translates to:
  /// **'Something nice'**
  String get somethingNice;

  /// No description provided for @deleteEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String deleteEventTitle(String title);

  /// No description provided for @deleteEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'This removes it from every week.'**
  String get deleteEveryWeek;

  /// No description provided for @deleteOnce.
  ///
  /// In en, this message translates to:
  /// **'It goes from this day for good.'**
  String get deleteOnce;

  /// No description provided for @helloTitle.
  ///
  /// In en, this message translates to:
  /// **'A page for every day'**
  String get helloTitle;

  /// No description provided for @helloBody.
  ///
  /// In en, this message translates to:
  /// **'A paper calendar to tear and decorate.\nWhich one is yours?'**
  String get helloBody;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @tearTitle.
  ///
  /// In en, this message translates to:
  /// **'Yesterday is done'**
  String get tearTitle;

  /// No description provided for @tearBody.
  ///
  /// In en, this message translates to:
  /// **'Go on, pull its page off.'**
  String get tearBody;

  /// No description provided for @tearForMe.
  ///
  /// In en, this message translates to:
  /// **'Tear it for me'**
  String get tearForMe;

  /// No description provided for @tornTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello, today'**
  String get tornTitle;

  /// No description provided for @tornBody.
  ///
  /// In en, this message translates to:
  /// **'Pull down if you ever want a page back.'**
  String get tornBody;

  /// No description provided for @yoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get yoursTitle;

  /// No description provided for @yoursBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the page to add a sticker.'**
  String get yoursBody;

  /// No description provided for @paperTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your paper'**
  String get paperTitle;

  /// No description provided for @paperBody.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time.'**
  String get paperBody;

  /// No description provided for @openCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open my calendar'**
  String get openCalendar;

  /// No description provided for @partOf.
  ///
  /// In en, this message translates to:
  /// **'Part {part} of {count}'**
  String partOf(String part, String count);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String stepOf(String step, String count);

  /// No description provided for @colorName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, rice{Rice} petal{Petal} mist{Mist} moss{Moss} butter{Butter} lilac{Lilac} night{Night} violet{Violet} blood{Blood} midnight{Midnight} graveyard{Graveyard} amber{Amber} ash{Ash} parchment{Parchment} chalk{Chalk} rust{Rust} blueprint{Blueprint} army{Army} kraft{Kraft} steel{Steel} carbon{Carbon} newsprint{Newsprint} rosewater{Rosewater} seaside{Seaside} pistachio{Pistachio} saffron{Saffron} mulberry{Mulberry} indigo{Indigo} other{}}'**
  String colorName(String name);

  /// No description provided for @paperNamed.
  ///
  /// In en, this message translates to:
  /// **'{color} paper'**
  String paperNamed(String color);

  /// No description provided for @paperName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, plain{Plain} ruled{Ruled} dotted{Dotted} squared{Squared} frame{Frame} webs{Webs} starlight{Starlight} damask{Damask} graph{Graph} logbook{Logbook} pegboard{Pegboard} isometric{Isometric} almanac{Almanac} ledger{Ledger} patchwork{Patchwork} copybook{Copybook} other{}}'**
  String paperName(String name);

  /// No description provided for @partName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, number{Date} weekday{Weekday} month{Month} year{Year} weather{Weather} sunrise{Sunrise} sunset{Sunset} art{Drawing} other{}}'**
  String partName(String name);

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendarName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, garden{Garden} dracula{Dracula} workshop{Workshop} oldtime{Old Times} other{}}'**
  String calendarName(String name);

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// No description provided for @paper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get paper;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @stepBefore.
  ///
  /// In en, this message translates to:
  /// **'Step before'**
  String get stepBefore;

  /// No description provided for @showIntroAgain.
  ///
  /// In en, this message translates to:
  /// **'Show the introduction again'**
  String get showIntroAgain;

  /// No description provided for @pullHint.
  ///
  /// In en, this message translates to:
  /// **'Pull up to tear, pull down to go back'**
  String get pullHint;

  /// No description provided for @sampleOf.
  ///
  /// In en, this message translates to:
  /// **'{name}: {value}'**
  String sampleOf(String name, String value);

  /// No description provided for @writeOtherWay.
  ///
  /// In en, this message translates to:
  /// **'Write it another way'**
  String get writeOtherWay;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @pageBefore.
  ///
  /// In en, this message translates to:
  /// **'Page before'**
  String get pageBefore;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'What you added to this page will be lost.'**
  String get leaveBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @keepDecorating.
  ///
  /// In en, this message translates to:
  /// **'Keep decorating'**
  String get keepDecorating;

  /// No description provided for @savePage.
  ///
  /// In en, this message translates to:
  /// **'Save page'**
  String get savePage;

  /// No description provided for @toolName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, text{Text} stickers{Stickers} washi{Washi} draw{Draw} other{}}'**
  String toolName(String name);

  /// No description provided for @writeSomething.
  ///
  /// In en, this message translates to:
  /// **'Write something'**
  String get writeSomething;

  /// No description provided for @drawHint.
  ///
  /// In en, this message translates to:
  /// **'Draw on the page with your finger'**
  String get drawHint;

  /// No description provided for @brushName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, thin{Thin brush} medium{Medium brush} thick{Thick brush} other{}}'**
  String brushName(String name);

  /// No description provided for @eraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get eraser;

  /// No description provided for @inkName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, ink{Ink} red{Red} orange{Orange} yellow{Yellow} green{Green} mint{Mint} teal{Teal} blue{Blue} sky{Sky} navy{Navy} purple{Purple} lilac{Lilac} pink{Pink} blush{Blush} brown{Brown} white{White} other{}}'**
  String inkName(String name);

  /// No description provided for @makeSticker.
  ///
  /// In en, this message translates to:
  /// **'Make a sticker'**
  String get makeSticker;

  /// No description provided for @yourSticker.
  ///
  /// In en, this message translates to:
  /// **'Your sticker'**
  String get yourSticker;

  /// No description provided for @stickerName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, leaf{Leaf sticker} sun{Sun sticker} coffee{Coffee sticker} heart{Heart sticker} strawberry{Strawberry sticker} plane{Plane sticker} cake{Cake sticker} flower{Flower sticker} camera{Camera sticker} cloud{Cloud sticker} gift{Gift sticker} star{Star sticker} bat{Bat sticker} fangs{Fangs sticker} skull{Skull sticker} pumpkin{Pumpkin sticker} rose{Rose sticker} raven{Raven sticker} potion{Potion sticker} coffin{Coffin sticker} candle{Candle sticker} ghost{Ghost sticker} spider{Spider sticker} goblet{Goblet sticker} motorbike{Motorbike sticker} gamepad{Gamepad sticker} dumbbell{Dumbbell sticker} football{Football sticker} flame{Flame sticker} helmet{Helmet sticker} trophy{Trophy sticker} gear{Gear sticker} headphones{Headphones sticker} glove{Boxing glove sticker} compass{Compass sticker} bolt{Lightning sticker} radio{Radio sticker} tea{Tea sticker} tram{Tram sticker} tarboosh{Tarboosh sticker} cassette{Cassette sticker} oud{Oud sticker} gramophone{Gramophone sticker} telephone{Telephone sticker} kanaka{Coffee pot sticker} lantern{Lantern sticker} felucca{Felucca sticker} television{Television sticker} other{}}'**
  String stickerName(String name);

  /// No description provided for @tapeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a tape to add it, or drag across the page'**
  String get tapeHint;

  /// No description provided for @makeTape.
  ///
  /// In en, this message translates to:
  /// **'Make a tape'**
  String get makeTape;

  /// No description provided for @yourTape.
  ///
  /// In en, this message translates to:
  /// **'Your tape'**
  String get yourTape;

  /// No description provided for @tapeName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, gingham{Gingham tape} confetti{Confetti tape} fern{Fern tape} waves{Waves tape} citrus{Citrus tape} stripes{Stripes tape} dots{Dots tape} kraft{Kraft tape} velvet{Velvet tape} web{Web tape} bats{Bats tape} chains{Chains tape} drips{Drips tape} bones{Bones tape} moons{Moons tape} thorns{Thorns tape} hazard{Hazard tape} camo{Camo tape} carbon{Carbon tape} ruler{Ruler tape} plate{Metal tape} denim{Denim tape} strap{Strap tape} race{Race tape} tentmaker{Tentmaker tape} news{News tape} ticket{Tickets tape} film{Film tape} tiles{Tiles tape} kilim{Kilim tape} airmail{Airmail tape} lattice{Lattice tape} other{}}'**
  String tapeName(String name);

  /// No description provided for @removeFromListTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from your list?'**
  String get removeFromListTitle;

  /// No description provided for @removeFromListBody.
  ///
  /// In en, this message translates to:
  /// **'Pages that already show it will keep it.'**
  String get removeFromListBody;

  /// No description provided for @pageToDecorate.
  ///
  /// In en, this message translates to:
  /// **'Page to decorate, {count, plural, =0{nothing on it yet} one{1 piece} other{{count} pieces}}'**
  String pageToDecorate(int count);

  /// No description provided for @createSticker.
  ///
  /// In en, this message translates to:
  /// **'Create sticker'**
  String get createSticker;

  /// No description provided for @stickerNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The sticker could not be saved.'**
  String get stickerNotSaved;

  /// No description provided for @finishName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, classic{Classic} holographic{Holographic} vintage{Vintage} stamp{Ink stamp} other{}}'**
  String finishName(String name);

  /// No description provided for @didNotWork.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get didNotWork;

  /// No description provided for @nothingStandsOut.
  ///
  /// In en, this message translates to:
  /// **'Nothing stands out here. Move closer, or put it on a plainer background.'**
  String get nothingStandsOut;

  /// No description provided for @tapeCutter.
  ///
  /// In en, this message translates to:
  /// **'Tape cutter. Drag to move, pinch to resize'**
  String get tapeCutter;

  /// No description provided for @cuttingOut.
  ///
  /// In en, this message translates to:
  /// **'Cutting it out…'**
  String get cuttingOut;

  /// No description provided for @tapeCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move, pinch to resize and turn'**
  String get tapeCameraHint;

  /// No description provided for @stickerCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Put one thing inside the frame'**
  String get stickerCameraHint;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @takeTape.
  ///
  /// In en, this message translates to:
  /// **'Make tape'**
  String get takeTape;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @backToCamera.
  ///
  /// In en, this message translates to:
  /// **'Back to the camera'**
  String get backToCamera;

  /// No description provided for @turnCamera.
  ///
  /// In en, this message translates to:
  /// **'Turn the camera around'**
  String get turnCamera;

  /// No description provided for @findPattern.
  ///
  /// In en, this message translates to:
  /// **'Find a pattern for your tape.'**
  String get findPattern;

  /// No description provided for @findSubject.
  ///
  /// In en, this message translates to:
  /// **'Find something for your sticker.'**
  String get findSubject;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @useWholePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use the whole photo'**
  String get useWholePhoto;

  /// No description provided for @photoTrouble.
  ///
  /// In en, this message translates to:
  /// **'{name, select, cameraDenied{Dayleaf may not use the camera. You can allow it in Settings.} photosDenied{Dayleaf may not see your photos. You can allow it in Settings.} cameraClosed{The camera did not open. Try a photo from your library.} cameraNotReady{The camera was not ready. Try again.} notOpened{This photo could not be opened. Try another one.} tooOld{Cutting out needs iOS 17 or later.} cutFailed{The phone could not cut this out.} noCutting{This phone cannot cut out photos yet.} other{}}'**
  String photoTrouble(String name);

  /// No description provided for @tickOff.
  ///
  /// In en, this message translates to:
  /// **'Tick off {title}'**
  String tickOff(String title);

  /// No description provided for @readyTask.
  ///
  /// In en, this message translates to:
  /// **'{name, select, gym{Gym} walk{Walk} run{Run} stretch{Stretching} doctor{Doctor} meeting{Meeting} study{Study} focus{Focus time} mail{Answer mail} lesson{Lesson} groceries{Groceries} cleaning{Tidy up} laundry{Laundry} cooking{Cook} bills{Pay bills} callFamily{Call family} coffee{Coffee with a friend} dinner{Dinner out} visit{Visit} birthday{Birthday} reading{Read} film{Film} haircut{Haircut} hobby{Hobby} rest{Rest} other{}}'**
  String readyTask(String name);

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, yours{Yours} health{Health} work{Work} home{Home} people{People} me{For me} other{}}'**
  String groupName(String name);

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @remindName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, now{On time} ten{10 min before} hour{1 hour before} off{None} other{}}'**
  String remindName(String name);

  /// No description provided for @remindBody.
  ///
  /// In en, this message translates to:
  /// **'{name, select, now{It is starting now. Off you go! 🍂} ten{In 10 minutes 🍂} hour{In one hour 🍂} other{}}'**
  String remindBody(String name);

  /// No description provided for @remindDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get remindDone;

  /// No description provided for @remindLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 10 minutes'**
  String get remindLater;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are turned off for Dayleaf. You can allow them in Settings.'**
  String get remindersOff;

  /// No description provided for @reminderFailed.
  ///
  /// In en, this message translates to:
  /// **'The phone did not take the reminder. Your plan is saved.'**
  String get reminderFailed;

  /// No description provided for @reminderPast.
  ///
  /// In en, this message translates to:
  /// **'This time has passed, so no reminder will come.'**
  String get reminderPast;

  /// No description provided for @reminderNextWeek.
  ///
  /// In en, this message translates to:
  /// **'This time has passed today. The first reminder comes next week.'**
  String get reminderNextWeek;

  /// No description provided for @lettersName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, brush{Brush} serif{Serif} round{Round} poster{Poster} gothic{Gothic} heavy{Heavy} press{Letterpress} other{}}'**
  String lettersName(String name);

  /// No description provided for @lookName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, plain{Plain} outline{Outline} sticker{Sticker} tape{On tape} other{}}'**
  String lookName(String name);

  /// No description provided for @lettersColour.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get lettersColour;

  /// No description provided for @edgeColour.
  ///
  /// In en, this message translates to:
  /// **'{name, select, outline{Outline} sticker{Edge} tape{Tape} other{}}'**
  String edgeColour(String name);

  /// No description provided for @anyColour.
  ///
  /// In en, this message translates to:
  /// **'Any colour'**
  String get anyColour;

  /// No description provided for @colourTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get colourTone;

  /// No description provided for @colourLight.
  ///
  /// In en, this message translates to:
  /// **'Light and dark'**
  String get colourLight;

  /// No description provided for @useColour.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get useColour;

  /// No description provided for @doneWriting.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneWriting;
}

class _WordsDelegate extends LocalizationsDelegate<Words> {
  const _WordsDelegate();

  @override
  Future<Words> load(Locale locale) {
    return SynchronousFuture<Words>(lookupWords(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_WordsDelegate old) => false;
}

Words lookupWords(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return WordsAr();
    case 'en':
      return WordsEn();
  }

  throw FlutterError(
    'Words.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
