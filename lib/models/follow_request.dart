/// Incoming follow request for the authenticated account.
class FollowRequest {
  final String followId;
  final String requesterAccountId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime requestedAtUtc;

  const FollowRequest({
    required this.followId,
    required this.requesterAccountId,
    required this.username,
    required this.requestedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  @Deprecated('Use requesterAccountId; follow requests are Account-scoped.')
  String get requesterUserId => requesterAccountId;

  factory FollowRequest.fromJson(Map<String, dynamic> json) => FollowRequest(
    followId: _requiredString(json, 'followId'),
    requesterAccountId: _requiredStringEither(
      json,
      'requesterAccountId',
      'requesterUserId',
    ),
    username: _requiredString(json, 'username'),
    displayName: _optionalString(json, 'displayName'),
    avatarUrl: _optionalString(json, 'avatarUrl'),
    requestedAtUtc: _requiredDateTime(json, 'requestedAtUtc'),
  );

  Map<String, dynamic> toJson() => {
    'followId': followId,
    'requesterAccountId': requesterAccountId,
    'username': username,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'requestedAtUtc': requestedAtUtc.toIso8601String(),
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
