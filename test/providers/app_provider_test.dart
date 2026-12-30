import 'package:flutter_test/flutter_test.dart';
import 'package:suitmediates/providers/app_provider.dart';

import '../support/fakes.dart';

void main() {
  late AppProvider provider;

  setUp(() => provider = AppProvider());

  test('trims the name and rejects a blank one', () {
    provider.updateName('   ');
    expect(provider.hasName, isFalse);

    provider.updateName('  John Doe ');
    expect(provider.hasName, isTrue);
    expect(provider.name, 'John Doe');
  });

  test('reports each kind of palindrome result', () {
    expect(provider.checkPalindrome(), PalindromeResult.emptyInput);

    provider.updateSentence('?!');
    expect(provider.checkPalindrome(), PalindromeResult.emptyInput);

    provider.updateSentence('kasur rusak');
    expect(provider.checkPalindrome(), PalindromeResult.palindrome);

    provider.updateSentence('suitmedia');
    expect(provider.palindromeResult, isNull);
    expect(provider.checkPalindrome(), PalindromeResult.notPalindrome);
    expect(provider.palindromeResult, PalindromeResult.notPalindrome);
  });

  test('selecting a user notifies listeners and keeps the name', () {
    provider.updateName('John Doe');
    var notifications = 0;
    provider.addListener(() => notifications++);

    provider.selectUser(buildUser(1));

    expect(notifications, 1);
    expect(provider.selectedUser?.fullName, 'First1 Last1');
    expect(provider.name, 'John Doe');
  });
}
