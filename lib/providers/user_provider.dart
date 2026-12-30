import 'package:flutter/foundation.dart';

import '../data/models/user_model.dart';
import '../data/models/user_page_model.dart';
import '../data/repositories/user_repository.dart';
import '../data/services/api_exception.dart';

/// Paginated user list shown on the third screen.
class UserProvider extends ChangeNotifier {
  UserProvider(this._repository);

  static const int perPage = 10;

  final UserRepository _repository;

  List<UserModel> _users = const [];
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  ApiException? _error;
  ApiException? _loadMoreError;
  bool _isDisposed = false;

  /// Bumped by every reload so that an older page request cannot append to the
  /// new list.
  int _generation = 0;

  List<UserModel> get users => _users;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage < _totalPages;

  /// Failure of the last first-page request.
  ApiException? get error => _error;

  /// Failure of the last next-page request.
  ApiException? get loadMoreError => _loadMoreError;

  /// Loads the first page unless users are already available.
  Future<void> loadInitial() async {
    if (_isLoading || _isRefreshing || _users.isNotEmpty) return;
    _isLoading = true;
    _error = null;
    await _loadFirstPage();
  }

  /// Reloads from page 1. The current list stays visible until the new one
  /// arrives, and is kept when the request fails.
  Future<void> refresh() async {
    if (_isLoading || _isRefreshing) return;
    _isRefreshing = true;
    await _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    _generation++;
    _isLoadingMore = false;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _fetch(1);
      _users = _withoutDuplicates(const [], page.users);
      _currentPage = 1;
      _totalPages = page.totalPages;
      _error = null;
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Appends the next page. Does nothing while another request is running or
  /// after the last page.
  Future<void> loadMore() async {
    if (_isLoading || _isRefreshing || _isLoadingMore || !hasMore) return;
    final generation = _generation;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _fetch(nextPage);
      if (generation != _generation) return;
      _users = _withoutDuplicates(_users, page.users);
      _currentPage = nextPage;
      // An empty page means the server has nothing left, whatever it reported.
      _totalPages = page.users.isEmpty ? nextPage : page.totalPages;
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _loadMoreError = error;
    } finally {
      if (generation == _generation) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<UserPageModel> _fetch(int page) =>
      _repository.fetchUsers(page: page, perPage: perPage);

  static List<UserModel> _withoutDuplicates(
    List<UserModel> current,
    List<UserModel> incoming,
  ) {
    final ids = {for (final user in current) user.id};
    return List.unmodifiable([
      ...current,
      for (final user in incoming)
        if (ids.add(user.id)) user,
    ]);
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
