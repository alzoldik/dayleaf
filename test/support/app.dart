import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/app/dayleaf_app.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/journal_store.dart';
import 'package:dayleaf/features/planner/data/sample_journal.dart';
import 'package:dayleaf/features/reminders/data/reminder_desk.dart';
import 'package:dayleaf/shared/language.dart';

/// A Tuesday.
final testToday = DateTime(2026, 7, 21);

class MemoryStore implements JournalStore {
  MemoryStore([this.saved, this.language = Language.english])
    : introSeen = true;

  /// A device on which the app was never opened.
  MemoryStore.fresh() : introSeen = false, language = Language.english;

  Journal? saved;
  final bool introSeen;

  /// What the samples are written in.
  final Language language;
  bool fails = false;

  @override
  Future<Journal?> load() async => introSeen
      ? (saved ?? sampleJournal(testToday, language)).copyWith(introSeen: true)
      : saved;

  @override
  Future<void> save(Journal journal) async {
    if (fails) throw const FileSystemException('full');
    saved = journal;
  }
}

/// A desk with one photo on it. The camera sees the same photo.
class FakePhotoDesk implements PhotoDesk {
  FakePhotoDesk({this.photo, this.subject, this.cameraProblem});

  Uint8List? photo;
  Uint8List? subject;

  /// Why the camera does not open.
  Exception? cameraProblem;

  /// Why the cutting does not work.
  PhotoProblem? cutProblem;
  bool isCameraOpen = false;
  Rect? near;
  final Map<String, Uint8List> files = {};

  @override
  Future<LiveView> openCamera({bool front = false}) async {
    if (cameraProblem case final problem?) throw problem;
    isCameraOpen = true;
    return const LiveView(1, Size(1080, 1920));
  }

  @override
  Future<LiveView> turnCamera() async => const LiveView(1, Size(1920, 1080));

  @override
  Future<Uint8List> takePhoto() async => photo!;

  @override
  Future<void> closeCamera() async => isCameraOpen = false;

  @override
  Future<Uint8List?> pick(PhotoFrom from) async => photo;

  @override
  Future<Cutout?> cutOut(Uint8List photo, {Rect? near}) async {
    this.near = near;
    if (cutProblem case final problem?) throw problem;
    return subject == null
        ? null
        : Cutout(subject!, const Rect.fromLTWH(.25, .3, .5, .3));
  }

  @override
  Future<void> save(String id, Uint8List png) async => files[id] = png;

  @override
  Future<Uint8List?> read(String id) async => files[id];

  @override
  Future<void> sweep(Set<String> used) async =>
      files.removeWhere((id, _) => !used.contains(id));
}

/// A phone that remembers what was planned instead of showing it.
class FakeReminderDesk implements ReminderDesk {
  FakeReminderDesk({
    this.allowed = true,
    this.isSupported = true,
    this.isFresh = false,
  });

  bool allowed;

  /// The user was not asked yet, so the phone takes nothing.
  bool isFresh;
  bool fails = false;
  @override
  final bool isSupported;
  int asked = 0;
  List<Reminder> planned = const [];
  final List<TaskKey> forgotten = [];
  List<TaskKey> done = [];
  TaskKey? opened;
  void Function()? _onNews;

  /// The user did something with a notification.
  void tell() => _onNews?.call();

  @override
  Future<bool> allow() async {
    asked++;
    // The user reads the question first.
    if (isFresh) await Future<void>.delayed(const Duration(seconds: 2));
    isFresh = false;
    return allowed;
  }

  @override
  Future<void> plan(List<Reminder> reminders, ReminderButtons buttons) async {
    if (fails) throw PlatformException(code: 'plan');
    if (allowed && !isFresh) planned = reminders;
  }

  @override
  Future<void> forget(List<TaskKey> tasks) async => forgotten.addAll(tasks);

  @override
  Future<List<TaskKey>> takeDone() async {
    final taken = done;
    done = [];
    return taken;
  }

  @override
  Future<TaskKey?> takeOpened() async {
    final taken = opened;
    opened = null;
    return taken;
  }

  @override
  void listen(void Function() onNews) => _onNews = onNews;
}

/// Without the real fonts, tests measure every letter as a box.
Future<void> loadFonts() async {
  const fonts = {
    'Instrument Serif': ['InstrumentSerif-Regular', 'InstrumentSerif-Italic'],
    'Nunito': ['Nunito'],
    'Caveat Brush': ['CaveatBrush-Regular'],
    'Aref Ruqaa': ['ArefRuqaa-Regular'],
    'Baloo Bhaijaan 2': ['BalooBhaijaan2'],
    'Marhey': ['Marhey'],
    'Lalezar': ['Lalezar-Regular'],
    'Blaka': ['Blaka'],
    'Changa': ['Changa'],
    'Rakkas': ['Rakkas'],
    'Rakkas Digits': ['RakkasDigits'],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

Future<MemoryStore> openApp(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  MemoryStore? store,
  FakePhotoDesk? photos,
  FakeReminderDesk? reminders,
  bool settle = true,
  Language phone = Language.english,
  DateTime? now,
}) async {
  tester.platformDispatcher.localesTestValue = [phone.locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final used = store ?? MemoryStore(null, phone);
  await tester.pumpWidget(
    DayleafApp(
      store: used,
      photos: photos ?? FakePhotoDesk(),
      reminders: reminders ?? FakeReminderDesk(),
      now: () => now ?? testToday,
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return used;
}
