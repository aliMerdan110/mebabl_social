class Repost {
  final String id;
  final String postId;
  final String userId;
  final DateTime createdAt;

  const Repost({
    required this.id,
    required this.postId,
    required this.userId,
    required this.createdAt,
  });

  factory Repost.fromJson(Map<String, dynamic> json) {
    return Repost(
      id: json['id'] as String,
      postId: json['postId'] as String,
      userId: json['userId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
