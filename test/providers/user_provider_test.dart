import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:suitmediates/data/models/user_page_model.dart';
import 'package:suitmediates/data/services/api_exception.dart';
import 'package:suitmediates/providers/user_provider.dart';

import '../support/fakes.dart';

const _offline = ApiException(ApiErrorType.noConnection);

List<int> _ids(UserProvider provider) =>
    provider.users.map((user) => user.id).toList();

void main() {
  test('loads the first page once', () async {
    final repository = FakeUserRepository.twoPages();
    final provider = UserProvider(repository);

    final first = provider.loadInitial();
    expect(provider.isLoading, isTrue);
    await Future.wait([first, provider.loadInitial()]);
    await provider.loadInitial();

    expect(repository.requestedPages, [1]);
    expect(provider.users, hasLength(10));
    expect(provider.isLoading, isFalse);
    expect(provider.hasMore, isTrue);
  });

  test('appends the next page and stops after the last one', () async {
    final repository = FakeUserRepository.twoPages();
    final provider = UserProvider(repository);
    await provider.loadInitial();

    await Future.wait([provider.loadMore(), provider.loadMore()]);
    await provider.loadMore();

    expect(repository.requestedPages, [1, 2]);
    expect(_ids(provider), idRange(1, 12));
    expect(provider.currentPage, 2);
    expect(provider.hasMore, isFalse);
  });

  test('skips users that are already listed', () async {
    final provider = UserProvider(
      FakeUserRepository(
        (page) async => page == 1
            ? buildPage(1, ids: idRange(1, 10))
            : buildPage(2, ids: idRange(9, 12)),
      ),
    );
    await provider.loadInitial();
    await provider.loadMore();

    expect(_ids(provider), idRange(1, 12));
  });

  test('stops paging when a page is empty', () async {
    final provider = UserProvider(
      FakeUserRepository(
        (page) async => buildPage(
          page,
          ids: page == 1 ? idRange(1, 10) : const [],
          totalPages: 9,
        ),
      ),
    );
    await provider.loadInitial();
    await provider.loadMore();

    expect(provider.hasMore, isFalse);
  });

  test('reports an empty response without an error', () async {
    final provider = UserProvider(
      FakeUserRepository(
        (_) async => buildPage(1, ids: const [], totalPages: 0),
      ),
    );
    await provider.loadInitial();

    expect(provider.users, isEmpty);
    expect(provider.error, isNull);
    expect(provider.hasMore, isFalse);
  });

  test('recovers from a failed first page', () async {
    final repository = FakeUserRepository((_) async => throw _offline);
    final provider = UserProvider(repository);
    await provider.loadInitial();
    expect(provider.error, _offline);
    expect(provider.isLoading, isFalse);

    repository.handler = FakeUserRepository.twoPages().handler;
    await provider.loadInitial();
    expect(provider.error, isNull);
    expect(provider.users, hasLength(10));
  });

  test('keeps the list when the next page fails, then retries', () async {
    final pages = FakeUserRepository.twoPages().handler;
    final repository = FakeUserRepository(
      (page) => page == 1 ? pages(1) : Future.error(_offline),
    );
    final provider = UserProvider(repository);
    await provider.loadInitial();
    await provider.loadMore();
    expect(provider.users, hasLength(10));
    expect(provider.loadMoreError, _offline);

    repository.handler = pages;
    await provider.loadMore();
    expect(provider.loadMoreError, isNull);
    expect(provider.users, hasLength(12));
  });

  test('refresh starts again from page 1', () async {
    final repository = FakeUserRepository.twoPages();
    final provider = UserProvider(repository);
    await provider.loadInitial();
    await provider.loadMore();

    final refresh = provider.refresh();
    expect(provider.isRefreshing, isTrue);
    expect(provider.users, hasLength(12));
    await provider.loadMore();
    await refresh;

    expect(repository.requestedPages, [1, 2, 1]);
    expect(_ids(provider), idRange(1, 10));
    expect(provider.currentPage, 1);
    expect(provider.isRefreshing, isFalse);
  });

  test('a failed refresh keeps the current list', () async {
    final repository = FakeUserRepository.twoPages();
    final provider = UserProvider(repository);
    await provider.loadInitial();

    repository.handler = (_) async => throw _offline;
    await provider.refresh();

    expect(provider.users, hasLength(10));
    expect(provider.error, _offline);
    expect(provider.isRefreshing, isFalse);
  });

  test('a refresh discards an older next-page response', () async {
    final slowPage = Completer<UserPageModel>();
    final repository = FakeUserRepository(
      (page) async =>
          page == 1 ? buildPage(1, ids: idRange(1, 10)) : slowPage.future,
    );
    final provider = UserProvider(repository);
    await provider.loadInitial();
    final loadMore = provider.loadMore();
    await provider.refresh();

    slowPage.complete(buildPage(2, ids: idRange(11, 12)));
    await loadMore;

    expect(_ids(provider), idRange(1, 10));
    expect(provider.currentPage, 1);
    expect(provider.isLoadingMore, isFalse);
  });

  test('a response after dispose is ignored', () async {
    final slowPage = Completer<UserPageModel>();
    final provider = UserProvider(FakeUserRepository((_) => slowPage.future));
    final load = provider.loadInitial();
    provider.dispose();

    slowPage.complete(buildPage(1, ids: const [1]));
    await expectLater(load, completes);
  });
}
