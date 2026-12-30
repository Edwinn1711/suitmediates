import 'user_model.dart';

/// One page of the `GET /api/users` response.
class UserPageModel {
  const UserPageModel({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.users,
  });

  /// Throws a [FormatException] when a field is missing or has the wrong type.
  factory UserPageModel.fromJson(Map<String, dynamic> json) {
    if (json case {
      'page': final int page,
      'per_page': final int perPage,
      'total': final int total,
      'total_pages': final int totalPages,
      'data': final List<dynamic> data,
    }) {
      return UserPageModel(
        page: page,
        perPage: perPage,
        total: total,
        totalPages: totalPages,
        users: [
          for (final item in data)
            if (item is Map<String, dynamic>)
              UserModel.fromJson(item)
            else
              throw const FormatException('Invalid user JSON'),
        ],
      );
    }
    throw const FormatException('Invalid user page JSON');
  }

  final int page;
  final int perPage;
  final int total;
  final int totalPages;
  final List<UserModel> users;
}
