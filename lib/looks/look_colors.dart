import 'package:flutter/material.dart';

/// The colours around the pages: of the desk, of the buttons on it and of the
/// words between them. Notes bring their own.
class LookColors extends ThemeExtension<LookColors> {
  const LookColors({
    required this.desk,
    required this.card,
    required this.ink,
    required this.soft,
    required this.line,
    required this.cloth,
    required this.onCloth,
    required this.accent,
    required this.picked,
    required this.onPicked,
    required this.chosen,
    required this.faint,
    required this.action,
    required this.onAction,
    required this.shadow,
  });

  final Color desk;

  /// Buttons, and everything else that lies on the desk.
  final Color card;
  final Color ink;

  /// For words that can wait.
  final Color soft;
  final Color line;

  /// The cover that holds the pages. Also marks what is turned on.
  final Color cloth;
  final Color onCloth;

  final Color accent;

  /// Behind the one that is open, in a row on a card.
  final Color picked;
  final Color onPicked;

  /// Behind one that was taken from several.
  final Color chosen;

  /// What is still to come.
  final Color faint;

  /// The main button of a screen.
  final Color action;
  final Color onAction;

  final Color shadow;

  bool get isDark => desk.computeLuminance() < .2;

  /// Over the screen below a note.
  Color get barrier => shadow.withAlpha(isDark ? 0x99 : 0x6B);

  @override
  LookColors copyWith() => this;

  @override
  LookColors lerp(LookColors? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LookColors(
      desk: mix(desk, other.desk),
      card: mix(card, other.card),
      ink: mix(ink, other.ink),
      soft: mix(soft, other.soft),
      line: mix(line, other.line),
      cloth: mix(cloth, other.cloth),
      onCloth: mix(onCloth, other.onCloth),
      accent: mix(accent, other.accent),
      picked: mix(picked, other.picked),
      onPicked: mix(onPicked, other.onPicked),
      chosen: mix(chosen, other.chosen),
      faint: mix(faint, other.faint),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      shadow: mix(shadow, other.shadow),
    );
  }
}
