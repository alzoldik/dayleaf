import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> read(String code) =>
      jsonDecode(File('lib/l10n/words_$code.arb').readAsStringSync())
          as Map<String, dynamic>;

  test('everything is said in both languages', () {
    Set<String> keys(String code) => {
      for (final key in read(code).keys)
        if (!key.startsWith('@')) key,
    };
    expect(keys('ar'), keys('en'));
  });

  test('no English is left in the Arabic words', () {
    for (final MapEntry(:key, :value) in read('ar').entries) {
      if (key.startsWith('@')) continue;
      final said = (value as String)
          // What only the code reads.
          .replaceAll(
            RegExp(r'\{\w+, (select|plural),|=?\w+(?=\{)|\{\w+\}'),
            '',
          )
          .replaceAll(RegExp('Dayleaf|iOS'), '');
      expect(said, isNot(matches(RegExp('[A-Za-z]'))), reason: key);
    }
  });
}
