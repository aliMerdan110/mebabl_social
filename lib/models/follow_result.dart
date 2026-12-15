/// Canonical status values returned by the follow graph.
abstract final class SocialFollowStatus {
  static const String pending = 'Pending';
  static const String accepted = 'Accepted';
}

/// Result of following a public or private account.
///
/// `status` is `Accepted` for public accounts and `Pending` for private ones.
class FollowResult {
  final String followId;
  final String followerAccountId;
  final String followedAccountId;
  final String status;
  final DateTime createdAt;

  const FollowResult({
    required this.followId,
    required this.followerAccountId,
    required this.followedAccountId,
    required this.status,
    required this.createdAt,
  });

  @Deprecated(
    'Use followerAccountId; social graph relations are Account-scoped.',
  )
  String get followerUserId => followerAccountId;

  @Deprecated(
    'Use followedAccountId; social graph relations are Account-scoped.',
  )
  String get followedUserId => followedAccountId;

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isAccepted => status.toLowerCase() == 'accepted';

  factory FollowResult.fromJson(Map<String, dynamic> json) => FollowResult(
    followId: _requiredString(json, 'followId'),
    followerAccountId: _requiredStringEither(
      json,
      'followerAccountId',
      'followerUserId',
    ),
    followedAccountId: _requiredStringEither(
      json,
      'followedAccountId',
      'followedUserId',
    ),
    status: _requiredString(json, 'status'),
    createdAt: _requiredDateTime(json, 'createdAt'),
  );

  Map<String, dynamic> toJson() => {
    'followId': followId,
    'followerAccountId': followerAccountId,
    'followedAccountId': followedAccountId,
    'status': status,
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

String _requiredStringEither(
  Map<String, dynamic> json,
  String canonicalKey,
  String legacyKey,
) {
  final value = json[canonicalKey] ?? json[legacyKey];
  if (value is String) return value;
  throw FormatException('Expected "$canonicalKey" to be a string.');
}
