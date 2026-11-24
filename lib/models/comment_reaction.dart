/// Canonical values accepted by SocialCommentReactions.
abstract final class SocialCommentReactionType {
  static const String like = 'Like';
  static const String love = 'Love';
  static const String haha = 'Haha';
  static const String wow = 'Wow';
  static const String sad = 'Sad';
  static const String angry = 'Angry';

  static const Set<String> values = {like, love, haha, wow, sad, angry};
}

class CommentReaction {
  final String id;
  final String commentId;
  final String userId;
  final String type;
  final DateTime createdAt;

  const CommentReaction({
    required this.id,
    required this.commentId,
    required this.userId,
    required this.type,
    required this.createdAt,
  });

  factory CommentReaction.fromJson(Map<String, dynamic> json) => CommentReaction(
        id: _requiredString(json, 'id'),
        commentId: _requiredString(json, 'commentId'),
        userId: _requiredString(json, 'userId'),
        type: _requiredString(json, 'type'),
        createdAt: _requiredDateTime(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'commentId': commentId,
        'userId': userId,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
      };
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
