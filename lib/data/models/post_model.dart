class PostModel {
  final int userId;
  final int id;
  final String title;
  final String body;

  const PostModel({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      userId: json['userId'] as int? ?? 0,
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'id': id,
        'title': title,
        'body': body,
      };

  /// Returns a formatted, capitalised title.
  String get formattedTitle {
    if (title.isEmpty) return title;
    return title[0].toUpperCase() + title.substring(1);
  }

  /// Returns body with line breaks replaced for cleaner display.
  String get formattedBody {
    return body.replaceAll('\n', ' ');
  }

  /// Stub: use post id as a seed to generate a deterministic "liked" count.
  int get likeCount => (id * 7 + 13) % 500 + 10;

  /// Stub: deterministic repost count.
  int get repostCount => (id * 3 + 5) % 200 + 5;
}
