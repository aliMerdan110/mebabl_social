/// A user's reaction to a post.
class Reaction {
  final String id;
  final String postId;
  final String accountId;
  final String type;
  final DateTime createdAt;

  const Reaction({
    required this.id,
    required this.postId,
    required this.accountId,
    required this.type,
    required this.createdAt,
  });

  @Deprecated('Use accountId; social reactions are Account-scoped.')
  String get userId => accountId;

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: _requiredString(json, 'id'),
      postId: _requiredString(json, 'postId'),
      accountId: _requiredStringEither(json, 'accountId', 'userId'),
      type: _requiredString(json, 'type'),
      createdAt: _requiredDateTime(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'accountId': accountId,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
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

String _requiredStringEither(
  Map<String, dynamic> json,
  String canonicalKey,
  String legacyKey,
) {
  final value = json[canonicalKey] ?? json[legacyKey];
  if (value is String) return value;
  throw FormatException('Expected "$canonicalKey" to be a string.');
}
