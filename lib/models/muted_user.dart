/// User muted by the authenticated account.
class MutedUser {
  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime mutedAtUtc;

  const MutedUser({
    required this.userId,
    required this.username,
    required this.mutedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  factory MutedUser.fromJson(Map<String, dynamic> json) => MutedUser(
        userId: _requiredString(json, 'userId'),
        username: _requiredString(json, 'username'),
        displayName: _optionalString(json, 'displayName'),
        avatarUrl: _optionalString(json, 'avatarUrl'),
        mutedAtUtc: _requiredDateTime(json, 'mutedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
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
