import 'package:flutter_test/flutter_test.dart';
import 'package:suitmediates/data/models/user_model.dart';
import 'package:suitmediates/data/models/user_page_model.dart';

const userJson = {
  'id': 1,
  'email': 'george.bluth@reqres.in',
  'first_name': 'George',
  'last_name': 'Bluth',
  'avatar': 'https://reqres.in/img/faces/1-image.jpg',
};

void main() {
  group('UserModel', () {
    test('parses every field', () {
      final user = UserModel.fromJson(userJson);

      expect(user.id, 1);
      expect(user.email, 'george.bluth@reqres.in');
      expect(user.firstName, 'George');
      expect(user.lastName, 'Bluth');
      expect(user.avatar, 'https://reqres.in/img/faces/1-image.jpg');
      expect(user.fullName, 'George Bluth');
    });

    test('serializes back to the same JSON', () {
      expect(UserModel.fromJson(userJson).toJson(), userJson);
    });

    test('rejects a missing field and a wrong type', () {
      expect(
        () => UserModel.fromJson({...userJson}..remove('email')),
        throwsFormatException,
      );
      expect(
        () => UserModel.fromJson({...userJson, 'id': '1'}),
        throwsFormatException,
      );
    });
  });

  group('UserPageModel', () {
    const pageJson = {
      'page': 1,
      'per_page': 10,
      'total': 12,
      'total_pages': 2,
      'data': [userJson],
    };

    test('parses paging values and users', () {
      final page = UserPageModel.fromJson(pageJson);

      expect(page.page, 1);
      expect(page.perPage, 10);
      expect(page.total, 12);
      expect(page.totalPages, 2);
      expect(page.users.single.fullName, 'George Bluth');
    });

    test('accepts an empty data array', () {
      final page = UserPageModel.fromJson({...pageJson, 'data': <Object>[]});
      expect(page.users, isEmpty);
    });

    test('rejects malformed data', () {
      expect(() => UserPageModel.fromJson({'page': 1}), throwsFormatException);
      expect(
        () => UserPageModel.fromJson({
          ...pageJson,
          'data': ['not a user'],
        }),
        throwsFormatException,
      );
    });
  });
}
