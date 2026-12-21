import 'package:api_posts/models/post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Post.fromJson преобразует JSON в модель Dart', () {
    final post = Post.fromJson({
      'id': 42,
      'userId': 7,
      'title': 'Заголовок',
      'body': 'Текст публикации',
    });

    expect(post.id, 42);
    expect(post.userId, 7);
    expect(post.title, 'Заголовок');
    expect(post.body, 'Текст публикации');
  });

  test('Некорректный тип поля вызывает FormatException', () {
    expect(
      () => Post.fromJson({
        'id': '42',
        'userId': 7,
        'title': 'Заголовок',
        'body': 'Текст публикации',
      }),
      throwsFormatException,
    );
  });
}
