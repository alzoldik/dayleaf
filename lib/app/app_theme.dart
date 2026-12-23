import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/language.dart';

/// The calendar on the screen: its colours and its lettering.
extension Looking on BuildContext {
  ThemeData get _theme => Theme.of(this);

  Look get look => _theme.extension<_LookMark>()!.look;
  LookKit get kit => look.kit;

  /// Those of a note, on a note.
  LookColors get colors => _theme.extension<LookColors>()!;
  LookLetters get letters => _theme.extension<LookLetters>()!;

  TextStyle title(
    double size, {
    Color? color,
    double height = 1.1,
    bool italic = true,
  }) => letters.title.style(
    language,
    size,
    color: color ?? colors.ink,
    // Arabic letters reach further below the line.
    height: language.isArabic ? height * 1.2 : height,
    italic: italic,
  );

  TextStyle plain(double size, {Color? color, double? height, int? weight}) =>
      letters.plain.style(
        language,
        size,
        color: color,
        height: height,
        weight: weight,
      );
}

/// [onNote] is for what stands on a note, which is another paper.
ThemeData appTheme(Look look, Language language, {bool onNote = false}) =>
    _themes[(look, language, onNote)] ??= _themeOf(look, language, onNote);

final _themes = <(Look, Language, bool), ThemeData>{};

ThemeData _themeOf(Look look, Language language, bool onNote) {
  final kit = look.kit;
  final colors = onNote ? kit.note.colors : kit.colors;
  final plain = kit.letters.plain;
  return ThemeData(
    colorScheme: ColorScheme.light(
      brightness: colors.isDark ? Brightness.dark : Brightness.light,
      primary: colors.action,
      onPrimary: colors.onAction,
      surface: colors.card,
      onSurface: colors.ink,
      onSecondaryContainer: colors.ink,
      error: colors.accent,
    ),
    scaffoldBackgroundColor: colors.desk,
    fontFamily: plain.family(language),
    fontFamilyFallback: plain.partner(language),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: kit.pickedShape(1.2),
        textStyle: plain.style(language, 16.5, weight: 700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        textStyle: plain.style(language, 16, weight: 700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.desk,
      hintStyle: TextStyle(color: colors.soft),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    extensions: [
      _LookMark(look),
      colors,
      kit.letters,
      onNote ? kit.note.icons : kit.icons,
    ],
  );
}

class _LookMark extends ThemeExtension<_LookMark> {
  const _LookMark(this.look);

  final Look look;

  @override
  _LookMark copyWith() => this;

  @override
  _LookMark lerp(_LookMark? other, double t) => t < .5 ? this : other!;
}

/// Dresses everything below it as one of the calendars, and changes softly
/// when it becomes another.
class Dressed extends StatelessWidget {
  const Dressed({super.key, required this.look, required this.child});

  final Look look;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: look.kit.colors.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: AnimatedTheme(
      data: appTheme(look, context.language),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      child: child,
    ),
  );
}

/// What stands on a note takes the colours of its paper.
class OnNote extends StatelessWidget {
  const OnNote({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(context.look, context.language, onNote: true),
    child: Builder(
      builder: (context) => DefaultTextStyle.merge(
        style: TextStyle(color: context.colors.ink),
        child: builder(context),
      ),
    ),
  );
}
