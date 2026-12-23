import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/presentation/home_screen.dart';
import 'package:dayleaf/features/photos/data/device_photo_desk.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/planner/data/device_journal_store.dart';
import 'package:dayleaf/features/planner/data/journal_store.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/reminders/data/device_reminder_desk.dart';
import 'package:dayleaf/features/reminders/data/reminder_desk.dart';
import 'package:dayleaf/features/reminders/logic/reminder_keeper.dart';
import 'package:dayleaf/features/reminders/presentation/reminder_picture.dart';
import 'package:dayleaf/l10n/words.dart';
import 'package:dayleaf/shared/language.dart';

class DayleafApp extends StatefulWidget {
  const DayleafApp({
    super.key,
    this.store,
    this.photos,
    this.reminders,
    this.now = DateTime.now,
  });

  final JournalStore? store;
  final PhotoDesk? photos;
  final ReminderDesk? reminders;
  final DateTime Function() now;

  @override
  State<DayleafApp> createState() => _DayleafAppState();
}

class _DayleafAppState extends State<DayleafApp> {
  late final _model = JournalModel(
    widget.store ?? DeviceJournalStore(),
    widget.photos ?? DevicePhotoDesk(),
  );

  late final _reminders = ReminderKeeper(
    _model,
    widget.reminders ?? DeviceReminderDesk(),
    widget.now,
    pictureOf: widget.reminders == null ? reminderPicture : null,
  );

  @override
  void dispose() {
    _reminders.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _model.chosenLanguage,
    builder: (context, language, _) => MaterialApp(
      title: 'Dayleaf',
      debugShowCheckedModeBanner: false,
      // Without a choice the app follows the phone.
      locale: language?.locale,
      localizationsDelegates: Words.localizationsDelegates,
      supportedLocales: Words.supportedLocales,
      builder: (context, child) {
        final language = Language.of(context);
        _model.language = language;
        return ValueListenableBuilder(
          valueListenable: _model.look,
          builder: (context, look, child) => Dressed(look: look, child: child!),
          // Rows of the week have a set height, so large text stops here.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.25,
            child: child!,
          ),
        );
      },
      home: HomeScreen(model: _model, reminders: _reminders, now: widget.now),
    ),
  );
}
