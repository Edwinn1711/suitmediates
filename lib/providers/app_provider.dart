import 'package:flutter/foundation.dart';

import '../core/utils/palindrome.dart';
import '../data/models/user_model.dart';

enum PalindromeResult { emptyInput, palindrome, notPalindrome }

/// State shared by the first and second screens.
class AppProvider extends ChangeNotifier {
  String _name = '';
  String _sentence = '';
  PalindromeResult? _palindromeResult;
  UserModel? _selectedUser;

  /// The entered name without surrounding whitespace.
  String get name => _name;
  String get sentence => _sentence;

  /// Result of the last check, or `null` once the sentence has changed.
  PalindromeResult? get palindromeResult => _palindromeResult;
  UserModel? get selectedUser => _selectedUser;

  bool get hasName => _name.isNotEmpty;

  void updateName(String value) {
    final trimmed = value.trim();
    if (trimmed == _name) return;
    _name = trimmed;
    notifyListeners();
  }

  void updateSentence(String value) {
    if (value == _sentence) return;
    _sentence = value;
    _palindromeResult = null;
    notifyListeners();
  }

  PalindromeResult checkPalindrome() {
    final PalindromeResult result;
    if (normalizeSentence(_sentence).isEmpty) {
      result = PalindromeResult.emptyInput;
    } else if (isPalindrome(_sentence)) {
      result = PalindromeResult.palindrome;
    } else {
      result = PalindromeResult.notPalindrome;
    }
    _palindromeResult = result;
    notifyListeners();
    return result;
  }

  void selectUser(UserModel user) {
    _selectedUser = user;
    notifyListeners();
  }
}
