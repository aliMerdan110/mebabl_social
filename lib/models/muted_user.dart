/// User muted by the authenticated account.
class MutedUser {
  final String accountId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime mutedAtUtc;

  const MutedUser({
    required this.accountId,
    required this.username,
    required this.mutedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  @Deprecated('Use accountId; mute relationships are Project Account-scoped.')
  String get userId => accountId;

  factory MutedUser.fromJson(Map<String, dynamic> json) => MutedUser(
    accountId: _requiredStringEither(json, 'accountId', 'userId'),
    username: _requiredString(json, 'username'),
    displayName: _optionalString(json, 'displayName'),
    avatarUrl: _optionalString(json, 'avatarUrl'),
    mutedAtUtc: _requiredDateTime(json, 'mutedAtUtc'),
  );

  Map<String, dynamic> toJson() => {
    'accountId': accountId,
    'username': username,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'mutedAtUtc': mutedAtUtc.toIso8601String(),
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
