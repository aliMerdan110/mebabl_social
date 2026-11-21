/// A repost event recorded by the Social API.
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
      id: _requiredString(json, 'id'),
      postId: _requiredString(json, 'postId'),
      userId: _requiredString(json, 'userId'),
      createdAt: _requiredDateTime(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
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
