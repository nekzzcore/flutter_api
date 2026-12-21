/// Модель одной публикации из API JSONPlaceholder.
class Post {
  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  final int id;
  final int userId;
  final String title;
  final String body;

  // Dio декодирует JSON; здесь проверяем поля и создаём объект Dart.
  factory Post.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final userId = json['userId'];
    final title = json['title'];
    final body = json['body'];

    if (id is! int || userId is! int || title is! String || body is! String) {
      throw const FormatException('Некорректный формат публикации');
    }

    return Post(id: id, userId: userId, title: title, body: body);
  }
}
