/// Aggregate relationship state for a profile as seen by the current user.
class SocialGraphStats {
  final int followersCount;
  final int followingCount;
  final bool isFollowing;
  final bool hasPendingFollowRequest;
  final bool isPrivateAccount;

  const SocialGraphStats({
    required this.followersCount,
    required this.followingCount,
    required this.isFollowing,
    required this.hasPendingFollowRequest,
    required this.isPrivateAccount,
  });

  factory SocialGraphStats.fromJson(Map<String, dynamic> json) => SocialGraphStats(
        followersCount: _integer(json, 'followersCount'),
        followingCount: _integer(json, 'followingCount'),
        isFollowing: _boolean(json, 'isFollowing'),
        hasPendingFollowRequest: _boolean(json, 'hasPendingFollowRequest'),
        isPrivateAccount: _boolean(json, 'isPrivateAccount'),
      );

  Map<String, dynamic> toJson() => {
        'followersCount': followersCount,
        'followingCount': followingCount,
        'isFollowing': isFollowing,
        'hasPendingFollowRequest': hasPendingFollowRequest,
        'isPrivateAccount': isPrivateAccount,
      };
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

bool _boolean(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
}
