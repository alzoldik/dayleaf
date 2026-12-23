import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/looks/dracula/dracula.dart';
import 'package:dayleaf/looks/garden/garden.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/oldtime/oldtime.dart';
import 'package:dayleaf/looks/workshop/workshop.dart';

extension LookKits on Look {
  LookKit get kit => switch (this) {
    Look.garden => const GardenKit(),
    Look.dracula => const DraculaKit(),
    Look.workshop => const WorkshopKit(),
    Look.oldtime => const OldtimeKit(),
  };
}

/// A page keeps what is stuck on it, in every calendar. So these know the
/// pieces of all of them.
Sticker? stickerNamed(String name) => _stickers[name];
Washi? tapeNamed(String name) => _tapes[name];

final _stickers = {
  for (final look in Look.values)
    for (final sticker in look.kit.stickers) sticker.name: sticker,
};
final _tapes = {
  for (final look in Look.values)
    for (final tape in look.kit.tapes) tape.name: tape,
};
