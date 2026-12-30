import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:suitmediates/data/models/user_model.dart';
import 'package:suitmediates/data/models/user_page_model.dart';
import 'package:suitmediates/data/repositories/user_repository.dart';

/// The avatar is empty so that widget tests never touch the network.
UserModel buildUser(int id) => UserModel(
  id: id,
  email: 'user$id@reqres.in',
  firstName: 'First$id',
  lastName: 'Last$id',
  avatar: '',
);

UserPageModel buildPage(
  int page, {
  required Iterable<int> ids,
  int totalPages = 2,
}) => UserPageModel(
  page: page,
  perPage: 10,
  total: 12,
  totalPages: totalPages,
  users: ids.map(buildUser).toList(),
);

Iterable<int> idRange(int from, int to) =>
    Iterable.generate(to - from + 1, (index) => from + index);

/// Answers through [handler] and records every requested page.
class FakeUserRepository implements UserRepository {
  FakeUserRepository(this.handler);

  /// 12 users over two pages, like the real Reqres data.
  FakeUserRepository.twoPages()
    : handler = ((page) async => page == 1
          ? buildPage(1, ids: idRange(1, 10))
          : buildPage(2, ids: idRange(11, 12)));

  Future<UserPageModel> Function(int page) handler;
  final List<int> requestedPages = [];

  @override
  Future<UserPageModel> fetchUsers({required int page, required int perPage}) {
    requestedPages.add(page);
    return handler(page);
  }
}

/// Dio transport that never opens a connection.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  FakeHttpAdapter.json(Object? body, {int statusCode = 200})
    : this.text(jsonEncode(body), statusCode: statusCode);

  FakeHttpAdapter.text(String body, {int statusCode = 200})
    : handler = ((_) async => ResponseBody.fromString(
        body,
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ));

  final Future<ResponseBody> Function(RequestOptions options) handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}
