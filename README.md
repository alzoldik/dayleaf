<h1 align="center">Dayleaf</h1>

<p align="center">
  A tear-off calendar you can decorate.<br>
  Built with Flutter, with every page, sticker and tape drawn in code.
</p>

<p align="center">
  <img src="docs/styles.png" alt="The same day in four calendars. Garden has painted cats, Dracula a castle under the moon, Workshop a wrench and a motorbike, and Old Times a radio and a glass of tea">
</p>

Pull a page and it bends, rips along its holes and falls. What you plan sits
under the page as strips of tape, and the page itself is yours to decorate.

<table>
  <tr>
    <td width="300"><img src="docs/styles.gif" width="280" alt="The pages of the calendar blow over from Garden to Dracula, Workshop, Old Times and back"></td>
    <td><h3>Four calendars, not four colors</h3>Garden, Dracula, Workshop and Old Times each have their own paper, cover, lettering, stickers, tapes, stamp and introduction, and a drawing for every day. Pick one and the pages blow over. Your tasks and decorations stay where they are.</td>
  </tr>
  <tr>
    <td width="300"><img src="docs/tear.gif" width="280" alt="Two pages bend, tear along their holes and fall. Then both are pulled back"></td>
    <td><h3>Paper that behaves</h3>A page bends where you hold it, tears hole by hole, and springs back if you let go too soon. Pull down to bring the last one back.</td>
  </tr>
  <tr>
    <td width="300"><img src="docs/tasks.gif" width="280" alt="A walk is picked from the suggestions and added. When the last task is ticked off, a stamp lands on the page"></td>
    <td><h3>Tasks that feel done</h3>Suggestions fill in the name, the length and the color. A pen strikes a task through, and a day with everything done gets a stamp. Reminders come with a picture of the task on its tape.</td>
  </tr>
  <tr>
    <td width="300"><img src="docs/decorate.gif" width="280" alt="A sticker, a strip of tape and the word Boo are put on a page"></td>
    <td><h3>Yours to decorate</h3>Stickers, washi tape laid with a finger, drawing, and text in several hands and looks. With undo and redo. On an iPhone the camera makes stickers and tapes too: it cuts one thing out of what it sees and draws a white edge around it.</td>
  </tr>
  <tr>
    <td width="300"><img src="docs/views.gif" width="280" alt="The page of today flies to its place in the week, then in the month, and back"></td>
    <td><h3>Day, week and month</h3>Each day is a small copy of its own page, and pages fly to their place between the three.</td>
  </tr>
  <tr>
    <td width="300"><img src="docs/arabic.gif" width="280" alt="The calendar in Arabic: a page is torn, then the week and the month are shown, from right to left"></td>
    <td><h3>English and Arabic</h3>Arabic reads from the right, with its own lettering in each calendar, Arabic numbers and weeks that start on Saturday.</td>
  </tr>
</table>

You can also tear through colors and patterns of paper, then move, rewrite or hide
the printed parts of the page. It is made for small phones and tablets, large text,
screen readers and reduced motion.

## Run it

```
flutter pub get
flutter run
```

To run on your own iPhone, choose your team under Signing & Capabilities in Xcode.

## How it works

| Part | What it does |
| --- | --- |
| `looks` | The four calendars. `look_kit.dart` lists all that a calendar has to draw, and each has a folder of its own |
| `features/tear/logic` | How a page bends, tears and falls, without any drawing |
| `features/tear/presentation` | Draws a page as bent paper with its shadow, and the pad that holds it |
| `features/leaf` | Everything on a page: how it is put together, stickers, tape, letters and photos |
| `features/decorate` | The page editor |
| `features/home` | Day, week and month, the pages that fly between them, and the task sheet |
| `features/intro` | The introduction: one day from dawn to night, in which you tear, decorate and choose your paper |
| `features/customize` | Calendar, color, paper, layout and language |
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
Marhey, Lalezar, Blaka, Changa and Rakkas, under the Open Font License. Each license is in
[assets/fonts](assets/fonts).
