<h1 align="center">Dayleaf</h1>

<p align="center">
  A tear-off calendar you can decorate.<br>
  Built with Flutter, with every page, sticker and tape drawn in code.
</p>

<p align="center">
  <img src="docs/demo.gif" width="300" alt="Two pages of a calendar bend, tear along their holes and fall. Two tasks are ticked off and a stamp lands on the page. The page gets the word Meow, a heart and a strip of tape. Then it flies to its place in the week and in the month">
</p>

Pull a page and it bends, rips along its holes and falls. What you plan sits
under the page as strips of tape, and the page itself is yours to decorate.

- **Paper that behaves.** A page bends where you hold it, tears hole by hole, and
  springs back if you let go too soon. Pull down to bring the last one back.
- **Decorate.** Stickers, washi tape laid with a finger, drawing, and text in four
  hands and four looks. With undo and redo.
- **Stickers from the camera.** Hold one thing inside the frame. The phone cuts it
  out, draws a white edge around it and prints it in one of four finishes. A tape
  can be cut out of what the camera sees too.
- **Tasks that feel done.** A pen strikes them through, and a day with everything
  done gets a stamp. Suggestions fill in the name, the length and the color.
- **Reminders** with a picture of the task on its tape. Tick it off from the
  notification, or be reminded again in 10 minutes.
- **Day, week and month.** Each day is a small copy of its own page, and pages fly
  to their place between the three.
- **English and Arabic.** Arabic reads from the right, with ruq'ah letters, Arabic
  numbers and weeks that start on Saturday.
- **Your paper.** Tear through colors and patterns, then move, rewrite or hide the
  printed parts of the page.
- Made for small phones and tablets, large text, screen readers and reduced motion.

## Run it

```
flutter pub get
flutter run
```

To run on your own iPhone, choose your team under Signing & Capabilities in Xcode.

## How it works

| Part | What it does |
| --- | --- |
| `features/tear/logic` | How a page bends, tears and falls, without any drawing |
| `features/tear/presentation` | Draws a page as bent paper with its shadow, and the pad that holds it |
| `features/leaf` | Everything on a page: brush, drawings, stickers, tape and letters |
| `features/decorate` | The page editor |
| `features/home` | Day, week and month, the pages that fly between them, and the task sheet |
| `features/intro` | The introduction: one day from dawn to night, in which you tear, decorate and choose your paper |
| `features/customize` | Color, paper, layout and language |
| `features/photos` | Photos to stickers and tape. The camera and the cutting are in `ios/Runner/LiveCamera.swift` and `SubjectCutter.swift` |
| `features/reminders` | What is planned, and its picture. The iPhone side is in `ios/Runner/Reminders.swift` |
| `features/planner` | Tasks, pieces and page style, and how they are saved. Replace `DeviceJournalStore` to use a server |
| `l10n` | Every word in both languages. Change the `.arb` files, the Dart files are made from them |
| `tool/app_icon.dart` | Draws the app icon by day, by night and tinted: `flutter test tool/app_icon.dart` |

The packages are `shared_preferences`, `path_provider`, `image_picker` and `intl`.

## Tests

```
flutter analyze
flutter test
```

## Good to know

- Everything stays on the device, photos too.
- **The weather is sample data.** `sampleWeather` is the one function a real service
  has to replace.
- **It was tried on a real iPhone, and not yet on Android.** The camera inside the
  app, cutting things out of a photo and the reminders are written for iPhone only.
  Cutting out needs iOS 17 or later.
- iOS keeps 64 notifications for an app, so the nearest 58 reminders are planned.
  Opening the app plans the next ones.
- To see what an iPhone has planned, start the app with `REMINDERS_REPORT`. The value
  `test` sends a notification too:

  ```
  xcrun devicectl device process launch --device <id> --terminate-existing --console \
    --environment-variables '{"REMINDERS_REPORT": "test"}' com.alzoldik.dayleaf
  ```

## Credits

The idea of a tear-off calendar that you decorate comes from a video of the app
Hibi, and the pages that blow over in the introduction from an animation by
TheLittleLabs. The name, drawings, texts, colors and code here are new.

The fonts are Instrument Serif, Nunito, Caveat Brush, Aref Ruqaa, Baloo Bhaijaan 2,
Marhey and Lalezar, under the Open Font License. Each license is in
[assets/fonts](assets/fonts).
