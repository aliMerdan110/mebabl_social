/// Confirmation returned when the authenticated user saves a post.
class Bookmark {
  final String id;
  final String postId;
  final DateTime createdAt;

  const Bookmark({
    required this.id,
    required this.postId,
    required this.createdAt,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
        id: _requiredString(json, 'id'),
        postId: _requiredString(json, 'postId'),
        createdAt: _requiredDateTime(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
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
