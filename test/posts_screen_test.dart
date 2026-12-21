import 'dart:async';

import 'package:api_posts/models/post.dart';
import 'package:api_posts/screens/posts_screen.dart';
import 'package:api_posts/services/posts_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePostsApi extends PostsApi {
  Future<List<Post>> Function() response = () async => const [];

  @override
  Future<List<Post>> fetchPosts({CancelToken? cancelToken}) => response();
}

void main() {
  testWidgets('Показывает загрузку, затем данные API', (tester) async {
    final api = FakePostsApi();
    addTearDown(api.close);
    final completer = Completer<List<Post>>();
    api.response = () => completer.future;

    await tester.pumpWidget(MaterialApp(home: PostsScreen(api: api)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const [
      Post(id: 1, userId: 2, title: 'Тестовый заголовок', body: 'Текст API'),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Тестовый заголовок'), findsOneWidget);
    expect(find.text('Текст API'), findsOneWidget);
    expect(find.text('Загружено: 1'), findsOneWidget);
  });

  testWidgets('После ошибки можно повторить запрос', (tester) async {
    final api = FakePostsApi();
    addTearDown(api.close);
    api.response = () async => throw const ApiException('Нет соединения');

    await tester.pumpWidget(MaterialApp(home: PostsScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Нет соединения'), findsOneWidget);

    api.response = () async => const [
      Post(id: 1, userId: 2, title: 'Успех', body: 'Данные получены'),
    ];
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();

    expect(find.text('Успех'), findsOneWidget);
  });
}
