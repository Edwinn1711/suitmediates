import '../models/user_page_model.dart';
import '../services/api_service.dart';

abstract interface class UserRepository {
  /// Throws an `ApiException` when the page cannot be loaded.
  Future<UserPageModel> fetchUsers({required int page, required int perPage});
}

class RemoteUserRepository implements UserRepository {
  const RemoteUserRepository(this._apiService);

  final ApiService _apiService;

  @override
  Future<UserPageModel> fetchUsers({required int page, required int perPage}) =>
      _apiService.getUsers(page: page, perPage: perPage);
}
