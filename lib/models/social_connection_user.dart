/// Public profile projection returned in follower/following lists.
class SocialConnectionUser {
  final String accountId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime followedAtUtc;

  const SocialConnectionUser({
    required this.accountId,
    required this.username,
    required this.followedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  @Deprecated('Use accountId; Project social graph entries identify Accounts.')
  String get userId => accountId;

  factory SocialConnectionUser.fromJson(Map<String, dynamic> json) =>
      SocialConnectionUser(
        accountId: _requiredStringEither(json, 'accountId', 'userId'),
        username: _requiredString(json, 'username'),
        displayName: _optionalString(json, 'displayName'),
        avatarUrl: _optionalString(json, 'avatarUrl'),
        followedAtUtc: _requiredDateTime(json, 'followedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
    'accountId': accountId,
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

String _requiredStringEither(
  Map<String, dynamic> json,
  String canonicalKey,
  String legacyKey,
) {
  final value = json[canonicalKey] ?? json[legacyKey];
  if (value is String) return value;
  throw FormatException('Expected "$canonicalKey" to be a string.');
}
