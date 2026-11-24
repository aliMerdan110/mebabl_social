/// Incoming follow request for the authenticated account.
class FollowRequest {
  final String followId;
  final String requesterUserId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime requestedAtUtc;

  const FollowRequest({
    required this.followId,
    required this.requesterUserId,
    required this.username,
    required this.requestedAtUtc,
    this.displayName,
    this.avatarUrl,
  });

  factory FollowRequest.fromJson(Map<String, dynamic> json) => FollowRequest(
        followId: _requiredString(json, 'followId'),
        requesterUserId: _requiredString(json, 'requesterUserId'),
        username: _requiredString(json, 'username'),
        displayName: _optionalString(json, 'displayName'),
        avatarUrl: _optionalString(json, 'avatarUrl'),
        requestedAtUtc: _requiredDateTime(json, 'requestedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'followId': followId,
        'requesterUserId': requesterUserId,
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
