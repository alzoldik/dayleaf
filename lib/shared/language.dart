import 'package:flutter/widgets.dart';

import 'package:dayleaf/l10n/words.dart';

/// The languages of the app. Each one also knows how its calendar is written:
/// the numbers, the names of days and months, and the day a week starts with.
enum Language {
  english('en', 'English'),
  arabic('ar', 'العربية');

  const Language(this.code, this.ownName);

  final String code;

  /// Its name for someone who reads it.
  final String ownName;

  Locale get locale => Locale(code);
  bool get isArabic => this == arabic;
  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static Language of(BuildContext context) =>
      named(Localizations.localeOf(context).languageCode) ?? english;

  static Language? named(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// The language something was written in, by its first letter. Null when there
  /// is no letter.
  static Language? ofText(String text) {
    final letter = RegExp(r'\p{L}', unicode: true).stringMatch(text);
    if (letter == null) return null;
    return RegExp(r'\p{Script=Arabic}', unicode: true).hasMatch(letter)
        ? arabic
        : english;
  }
}

extension Speaking on BuildContext {
  /// Everything the app says, in the language on the screen.
  Words get words => Words.of(this);
  Language get language => Language.of(this);
}
