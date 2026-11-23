/// A comment attached to a post.
///
/// [parentCommentId] is nullable and identifies the parent comment for a reply.
class Comment {
  final String id;
  final String postId;
  final String ownerId;
  final String? parentCommentId;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  const Comment({
    required this.id,
    required this.postId,
    required this.ownerId,
    this.parentCommentId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: _requiredString(json, 'id'),
      postId: _requiredString(json, 'postId'),
      ownerId: _requiredString(json, 'ownerId'),
      parentCommentId: json['parentCommentId'] as String?,
      text: _requiredString(json, 'text'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      updatedAt: _optionalDateTime(json, 'updatedAt'),
      isDeleted: json['isDeleted'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'ownerId': ownerId,
      'parentCommentId': parentCommentId,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isDeleted': isDeleted,
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string.');
}

DateTime? _optionalDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be null or an ISO-8601 string.');
}
