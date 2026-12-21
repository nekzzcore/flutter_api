import 'package:api_posts/services/posts_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late PostsApi api;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    api = PostsApi(dio: dio);
  });

  tearDown(() => api.close());

  test('GET /posts и парсинг списка публикаций', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, '/posts');
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: [
                {'id': 1, 'userId': 2, 'title': 'Привет', 'body': 'Текст'},
              ],
            ),
          );
        },
      ),
    );

    final posts = await api.fetchPosts();

    expect(posts, hasLength(1));
    expect(posts.single.title, 'Привет');
    expect(posts.single.userId, 2);
  });

  test('Ошибка HTTP 404 преобразуется в понятное сообщение', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException.badResponse(
              statusCode: 404,
              requestOptions: options,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 404,
              ),
            ),
          );
        },
      ),
    );

    await expectLater(
      api.fetchPosts(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          contains('404'),
        ),
      ),
    );
  });

  test('Отсутствие соединения обрабатывается', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          );
        },
      ),
    );

    await expectLater(api.fetchPosts(), throwsA(isA<ApiException>()));
  });

  test('Некорректный JSON обрабатывается', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {'unexpected': true},
            ),
          );
        },
      ),
    );

    await expectLater(api.fetchPosts(), throwsA(isA<ApiException>()));
  });

  test('Пустой массив преобразуется в пустой список', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: [],
            ),
          );
        },
      ),
    );

    expect(await api.fetchPosts(), isEmpty);
  });
}
