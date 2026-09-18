class Reaction {
  final String id;
  final String postId;
  final String userId;
  final String type;
  final DateTime createdAt;

  const Reaction({
    required this.id,
    required this.postId,
    required this.userId,
    required this.type,
    required this.createdAt,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: json['id'] as String,
      postId: json['postId'] as String,
      userId: json['userId'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
