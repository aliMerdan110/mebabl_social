/// Public profile projection returned in follower/following lists.
class SocialConnectionUser {
  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime followedAtUtc;

  const SocialConnectionUser({
    required this.userId,
    required this.username,
    required this.followedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  factory SocialConnectionUser.fromJson(Map<String, dynamic> json) =>
      SocialConnectionUser(
        userId: _requiredString(json, 'userId'),
        username: _requiredString(json, 'username'),
        displayName: _optionalString(json, 'displayName'),
        avatarUrl: _optionalString(json, 'avatarUrl'),
        followedAtUtc: _requiredDateTime(json, 'followedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'displayName': displayName,
        'avatarUrl': avatarUrl,
        'followedAtUtc': followedAtUtc.toIso8601String(),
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

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string.');
}
