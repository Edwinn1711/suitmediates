final RegExp _ignoredCharacters = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// Lowercases [text] and drops everything except letters and digits.
String normalizeSentence(String text) =>
    text.toLowerCase().replaceAll(_ignoredCharacters, '');

/// Whether [text] reads the same in both directions, ignoring case, spaces and
/// punctuation. Text without any letter or digit is not a palindrome.
bool isPalindrome(String text) {
  final characters = normalizeSentence(text).runes.toList();
  if (characters.isEmpty) return false;

  for (var i = 0, j = characters.length - 1; i < j; i++, j--) {
    if (characters[i] != characters[j]) return false;
  }
  return true;
}
