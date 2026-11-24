/// Mention inbox item returned only to the mentioned user.
class SocialMention {
  final String id;
  final String mentioningUserId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final String? postId;
  final String? commentId;
  final String? contentExcerpt;
  final bool isRead;
  final DateTime createdAtUtc;
  final DateTime? readAtUtc;

  const SocialMention({
    required this.id,
    required this.mentioningUserId,
    required this.username,
    required this.isRead,
    required this.createdAtUtc,
    this.displayName,
    this.avatarUrl,
    this.postId,
    this.commentId,
    this.contentExcerpt,
    this.readAtUtc,
  });

  factory SocialMention.fromJson(Map<String, dynamic> json) => SocialMention(
        id: _requiredString(json, 'id'),
        mentioningUserId: _requiredString(json, 'mentioningUserId'),
        username: _requiredString(json, 'username'),
        displayName: _optionalString(json, 'displayName'),
        avatarUrl: _optionalString(json, 'avatarUrl'),
        postId: _optionalString(json, 'postId'),
        commentId: _optionalString(json, 'commentId'),
        contentExcerpt: _optionalString(json, 'contentExcerpt'),
        isRead: _boolean(json, 'isRead'),
        createdAtUtc: _requiredDateTime(json, 'createdAtUtc'),
        readAtUtc: _optionalDateTime(json, 'readAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'mentioningUserId': mentioningUserId,
        'username': username,
        'displayName': displayName,
        'avatarUrl': avatarUrl,
        'postId': postId,
        'commentId': commentId,
        'contentExcerpt': contentExcerpt,
        'isRead': isRead,
        'createdAtUtc': createdAtUtc.toIso8601String(),
        'readAtUtc': readAtUtc?.toIso8601String(),
      };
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

bool _boolean(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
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
  throw FormatException('Expected "$key" to be an ISO-8601 string or null.');
}
