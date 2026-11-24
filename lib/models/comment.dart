/// A comment or nested reply attached to a post.
///
/// The backend returns comments as a flat, paginated collection. Use
/// [SocialCommentTree] to build a nested representation from one or more
/// loaded pages.
class Comment {
  final String id;
  final String postId;
  final String ownerId;
  final String? parentCommentId;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;
  final int reactionCount;
  final String? myReaction;

  const Comment({
    required this.id,
    required this.postId,
    required this.ownerId,
    this.parentCommentId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
    this.reactionCount = 0,
    this.myReaction,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: _requiredString(json, 'id'),
      postId: _requiredString(json, 'postId'),
      ownerId: _requiredString(json, 'ownerId'),
      parentCommentId: _optionalString(json, 'parentCommentId'),
      text: _requiredString(json, 'text'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      updatedAt: _optionalDateTime(json, 'updatedAt'),
      isDeleted: _optionalBool(json, 'isDeleted') ?? false,
      reactionCount: _optionalInt(json, 'reactionCount') ?? 0,
      myReaction: _optionalString(json, 'myReaction'),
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
      'reactionCount': reactionCount,
      'myReaction': myReaction,
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string or null.');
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

bool? _optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean or null.');
}

int? _optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number or null.');
}
