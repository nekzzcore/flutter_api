import 'package:dio/dio.dart';

import '../models/post.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Отдельный слой для сетевых запросов и обработки ошибок.
class PostsApi {
  PostsApi({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://jsonplaceholder.typicode.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                responseType: ResponseType.json,
              ),
            );

  final Dio _dio;

  Future<List<Post>> fetchPosts({CancelToken? cancelToken}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/posts',
        cancelToken: cancelToken,
      );

      // Dio уже преобразовал JSON в список. Повторный jsonDecode не нужен.
      final data = response.data;
      if (data is! List) {
        throw const FormatException('Ожидался JSON-массив');
      }

      return data.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Ожидался JSON-объект');
        }
        return Post.fromJson(item);
      }).toList(growable: false);
    } on DioException catch (error) {
      // Пользователь получает понятное сообщение вместо технического стека.
      throw ApiException(_messageFor(error));
    } on FormatException {
      throw const ApiException('Сервер вернул данные в неожиданном формате.');
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Сервер не ответил вовремя. Попробуйте ещё раз.';
      case DioExceptionType.connectionError:
        return 'Нет соединения с сервером. Проверьте интернет.';
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        if (status == 404) {
          return 'Запрошенный адрес не найден (HTTP 404).';
        }
        return 'Ошибка сервера (HTTP ${status ?? "?"}).';
      case DioExceptionType.badCertificate:
        return 'Не удалось установить безопасное соединение.';
      case DioExceptionType.cancel:
        return 'Запрос отменён.';
      case DioExceptionType.unknown:
        if (error.error is FormatException) {
          return 'Сервер вернул некорректный JSON.';
        }
        return 'Не удалось загрузить данные. Проверьте соединение.';
    }
  }

  void close() => _dio.close(force: true);
}
