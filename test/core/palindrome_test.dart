import 'package:flutter_test/flutter_test.dart';
import 'package:suitmediates/core/utils/palindrome.dart';

void main() {
  const cases = {
    'kasur rusak': true,
    'step on no pets': true,
    'put it up': true,
    'suitmedia': false,
    'Madam': true,
    'A man, a plan, a canal: Panama!': true,
    'Hello World': false,
    '12321': true,
    '12 34': false,
    'été': true,
    'a': true,
    '': false,
    '   ': false,
    '?!.': false,
  };

  for (final MapEntry(key: text, value: expected) in cases.entries) {
    test('isPalindrome("$text") is $expected', () {
      expect(isPalindrome(text), expected);
    });
  }
}
