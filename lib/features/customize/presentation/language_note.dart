import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// Lets the user choose the language of the app. Each one is written in its own
/// letters, so it can be found from a language one cannot read.
Future<Language?> askForLanguage(BuildContext context) => showNote<Language>(
  context,
  icon: CuteIcon.language,
  title: context.words.language,
  children: (context) => [
    const SizedBox(height: 14),
    for (final language in Language.values) _LanguageRow(language),
    const SizedBox(height: 8),
  ],
);

class _LanguageRow extends StatelessWidget {
  const _LanguageRow(this.language);

  final Language language;

  @override
  Widget build(BuildContext context) {
    final isOn = language == context.language;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: isOn,
        child: Material(
          color: isOn
              ? context.colors.chosen
              : context.colors.ink.withAlpha(0x0D),
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.pop(context, isOn ? null : language);
            },
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      language.ownName,
                      style: context.letters.hand.style(
                        language,
                        25,
                        height: 1.2,
                        color: context.colors.ink,
                      ),
                    ),
                  ),
                  if (isOn) const CuteIconView(CuteIcon.check, size: 26),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
