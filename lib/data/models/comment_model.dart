class CommentModel {
  final int postId;
  final int id;
  final String name;
  final String email;
  final String body;

  const CommentModel({
    required this.postId,
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      postId: json['postId'] as int? ?? 0,
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'id': id,
        'name': name,
        'email': email,
        'body': body,
      };

  /// Returns the commenter's initials from their email username.
  String get initials {
    final parts = email.split('@').first.split('.');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return email.isNotEmpty ? email[0].toUpperCase() : '?';
  }

  /// Generates a deterministic avatar URL for the commenter.
  String get avatarUrl =>
      'https://api.dicebear.com/7.x/avataaars/svg?seed=${email.split('@').first}';
}
