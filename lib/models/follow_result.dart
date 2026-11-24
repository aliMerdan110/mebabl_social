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
  final String followerUserId;
  final String followedUserId;
  final String status;
  final DateTime createdAt;

  const FollowResult({
    required this.followId,
    required this.followerUserId,
    required this.followedUserId,
    required this.status,
    required this.createdAt,
  });

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isAccepted => status.toLowerCase() == 'accepted';

  factory FollowResult.fromJson(Map<String, dynamic> json) => FollowResult(
        followId: _requiredString(json, 'followId'),
        followerUserId: _requiredString(json, 'followerUserId'),
        followedUserId: _requiredString(json, 'followedUserId'),
        status: _requiredString(json, 'status'),
        createdAt: _requiredDateTime(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => {
        'followId': followId,
        'followerUserId': followerUserId,
        'followedUserId': followedUserId,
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
