/// Hashtag metrics as returned by search and trending endpoints.
class SocialHashtag {
  final String name;
  final String normalizedName;
  final int postCount;
  final int commentCount;
  final int usageCount;
  final DateTime? lastUsedAtUtc;

  const SocialHashtag({
    required this.name,
    required this.normalizedName,
    required this.postCount,
    required this.commentCount,
    required this.usageCount,
    this.lastUsedAtUtc,
  });

  factory SocialHashtag.fromJson(Map<String, dynamic> json) => SocialHashtag(
        name: _requiredString(json, 'name'),
        normalizedName: _requiredString(json, 'normalizedName'),
        postCount: _integer(json, 'postCount'),
        commentCount: _integer(json, 'commentCount'),
        usageCount: _integer(json, 'usageCount'),
        lastUsedAtUtc: _optionalDateTime(json, 'lastUsedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'normalizedName': normalizedName,
        'postCount': postCount,
        'commentCount': commentCount,
        'usageCount': usageCount,
        'lastUsedAtUtc': lastUsedAtUtc?.toIso8601String(),
      };
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

DateTime? _optionalDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string or null.');
}
