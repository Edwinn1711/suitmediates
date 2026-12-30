import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:suitmediates/app.dart';
import 'package:suitmediates/core/constants/app_strings.dart';
import 'package:suitmediates/data/services/api_exception.dart';
import 'package:suitmediates/screens/first_screen/first_screen.dart';
import 'package:suitmediates/screens/second_screen/second_screen.dart';
import 'package:suitmediates/screens/third_screen/third_screen.dart';

import '../support/fakes.dart';

const _phone = Size(375, 812);

final _nameField = find.byType(TextField).first;
final _sentenceField = find.byType(TextField).last;

Future<void> _pumpApp(
  WidgetTester tester,
  FakeUserRepository repository, {
  Size size = _phone,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(App(userRepository: repository));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _openThirdScreen(WidgetTester tester) async {
  await tester.enterText(_nameField, 'John Doe');
  await _tapText(tester, AppStrings.next);
  await _tapText(tester, AppStrings.chooseUser);
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Poppins');
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    }
    await loader.load();
  });

  group('First screen', () {
    const cases = {
      '': (AppStrings.validationTitle, 'Please enter a sentence.'),
      'kasur rusak': (AppStrings.palindromeTitle, 'isPalindrome'),
      'suitmedia': (AppStrings.palindromeTitle, 'not palindrome'),
    };
    for (final MapEntry(key: sentence, value: (title, message))
        in cases.entries) {
      testWidgets('CHECK with "$sentence" shows "$message"', (tester) async {
        await _pumpApp(tester, FakeUserRepository.twoPages());
        await tester.enterText(_sentenceField, sentence);
        await _tapText(tester, AppStrings.check);

        expect(find.text(title), findsOneWidget);
        expect(find.text(message), findsOneWidget);

        await _tapText(tester, AppStrings.ok);
        expect(find.byType(AlertDialog), findsNothing);
      });
    }

    testWidgets('NEXT needs a name', (tester) async {
      await _pumpApp(tester, FakeUserRepository.twoPages());
      await tester.enterText(_nameField, '   ');
      await _tapText(tester, AppStrings.next);

      expect(find.text(AppStrings.emptyName), findsOneWidget);
      expect(find.byType(SecondScreen), findsNothing);
    });
  });

  testWidgets('selecting a user updates the existing second screen', (
    tester,
  ) async {
    await _pumpApp(tester, FakeUserRepository.twoPages());
    await tester.enterText(_nameField, ' John Doe ');
    await _tapText(tester, AppStrings.next);

    expect(find.text(AppStrings.welcome), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text(AppStrings.selectedUserPlaceholder), findsOneWidget);
    final secondScreen = tester.element(find.byType(SecondScreen));

    await _tapText(tester, AppStrings.chooseUser);
    await _tapText(tester, 'First3 Last3');

    expect(find.byType(ThirdScreen), findsNothing);
    expect(tester.element(find.byType(SecondScreen)), same(secondScreen));
    expect(find.text('First3 Last3'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(FirstScreen), findsOneWidget);
    expect(find.text(' John Doe '), findsOneWidget);
  });

  testWidgets('going back without a choice keeps the selection', (
    tester,
  ) async {
    final repository = FakeUserRepository.twoPages();
    await _pumpApp(tester, repository);
    await _openThirdScreen(tester);
    await _tapText(tester, 'First2 Last2');
    await _tapText(tester, AppStrings.chooseUser);
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();

    expect(find.text('First2 Last2'), findsOneWidget);
    expect(repository.requestedPages.where((page) => page == 1), hasLength(1));
  });

  group('Third screen', () {
    testWidgets('scrolling loads the next page', (tester) async {
      final repository = FakeUserRepository.twoPages();
      await _pumpApp(tester, repository, size: const Size(375, 600));
      await _openThirdScreen(tester);
      expect(repository.requestedPages, [1]);

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1, 2]);
      expect(find.text('First12 Last12'), findsOneWidget);
    });

    testWidgets('a tall screen loads the next page without scrolling', (
      tester,
    ) async {
      final repository = FakeUserRepository.twoPages();
      await _pumpApp(tester, repository, size: const Size(800, 1400));
      await _openThirdScreen(tester);

      expect(repository.requestedPages, [1, 2]);
      expect(find.text('First12 Last12'), findsOneWidget);
    });

    testWidgets('pull to refresh requests page 1 again', (tester) async {
      final repository = FakeUserRepository.twoPages();
      await _pumpApp(tester, repository, size: const Size(375, 600));
      await _openThirdScreen(tester);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1, 1]);
    });

    testWidgets('a failed refresh keeps the list and shows a message', (
      tester,
    ) async {
      final repository = FakeUserRepository.twoPages();
      await _pumpApp(tester, repository, size: const Size(375, 600));
      await _openThirdScreen(tester);

      const error = ApiException(ApiErrorType.server);
      repository.handler = (_) async => throw error;
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(error.message), findsOneWidget);
      expect(find.text('First1 Last1'), findsOneWidget);
    });

    testWidgets('an empty response shows the empty state', (tester) async {
      await _pumpApp(
        tester,
        FakeUserRepository(
          (_) async => buildPage(1, ids: const [], totalPages: 0),
        ),
      );
      await _openThirdScreen(tester);

      expect(find.text('No Users Found'), findsOneWidget);
      expect(
        find.text('There are currently no users available.'),
        findsOneWidget,
      );
      expect(find.text(AppStrings.retry), findsOneWidget);
    });

    testWidgets('Retry recovers from an error', (tester) async {
      const error = ApiException(ApiErrorType.unauthorized, statusCode: 403);
      final repository = FakeUserRepository((_) async => throw error);
      await _pumpApp(tester, repository);
      await _openThirdScreen(tester);
      expect(find.text(error.message), findsOneWidget);

      repository.handler = FakeUserRepository.twoPages().handler;
      await _tapText(tester, AppStrings.retry);
      expect(find.text('First1 Last1'), findsOneWidget);
    });

    testWidgets('a failed next page offers Retry in the list', (tester) async {
      final pages = FakeUserRepository.twoPages().handler;
      final repository = FakeUserRepository(
        (page) => page == 1
            ? pages(1)
            : Future.error(const ApiException(ApiErrorType.timeout)),
      );
      await _pumpApp(tester, repository, size: const Size(800, 1400));
      await _openThirdScreen(tester);
      expect(repository.requestedPages, [1, 2]);

      repository.handler = pages;
      await _tapText(tester, AppStrings.retry);
      expect(find.text('First12 Last12'), findsOneWidget);
    });
  });

  for (final (size, textScale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(812, 375), 1.0),
    (Size(1024, 1366), 1.0),
  ]) {
    testWidgets('no overflow at $size with text scale $textScale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpApp(tester, FakeUserRepository.twoPages(), size: size);
      await _openThirdScreen(tester);
      await _tapText(tester, 'First1 Last1');

      expect(tester.takeException(), isNull);
      expect(find.byType(SecondScreen), findsOneWidget);
    });
  }
}
