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
  final String accountId;
  final String type;
  final DateTime createdAt;

  const CommentReaction({
    required this.id,
    required this.commentId,
    required this.accountId,
    required this.type,
    required this.createdAt,
  });

  @Deprecated('Use accountId; social reactions are Account-scoped.')
  String get userId => accountId;

  factory CommentReaction.fromJson(Map<String, dynamic> json) =>
      CommentReaction(
        id: _requiredString(json, 'id'),
        commentId: _requiredString(json, 'commentId'),
        accountId: _requiredStringEither(json, 'accountId', 'userId'),
        type: _requiredString(json, 'type'),
        createdAt: _requiredDateTime(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'commentId': commentId,
    'accountId': accountId,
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

String _requiredStringEither(
  Map<String, dynamic> json,
  String canonicalKey,
  String legacyKey,
) {
  final value = json[canonicalKey] ?? json[legacyKey];
  if (value is String) return value;
  throw FormatException('Expected "$canonicalKey" to be a string.');
}
