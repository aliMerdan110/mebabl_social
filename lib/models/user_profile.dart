import 'social_post.dart';

/// Public-safe profile projection returned by `/api/sdk/profiles`.
///
/// The profile belongs to a Project Account. Posts included in this projection
/// are parsed through the same `SocialPost` contract used by the Social API.
class MebablUserProfile {
  final String accountId;
  final String username;
  final String displayName;
  final String? bio;
  final String? headline;
  final String? websiteUrl;
  final String? location;
  final String? avatarUrl;
  final String? coverUrl;
  final bool isPrivateAccount;
  final bool isOwnProfile;
  final bool isFollowing;
  final bool hasPendingFollowRequest;
  final bool canViewPosts;
  final bool canViewFollowers;
  final bool canViewFollowing;
  final int followersCount;
  final int followingCount;
  final int visiblePostsCount;
  final DateTime joinedAtUtc;
  final List<SocialPost> posts;
  final bool hasMorePosts;

  const MebablUserProfile({
    required this.accountId,
    required this.username,
    required this.displayName,
    required this.isPrivateAccount,
    required this.isOwnProfile,
    required this.isFollowing,
    required this.hasPendingFollowRequest,
    required this.canViewPosts,
    required this.canViewFollowers,
    required this.canViewFollowing,
    required this.followersCount,
    required this.followingCount,
    required this.visiblePostsCount,
    required this.joinedAtUtc,
    required this.posts,
    required this.hasMorePosts,
    this.bio,
    this.headline,
    this.websiteUrl,
    this.location,
    this.avatarUrl,
    this.coverUrl,
  });

  factory MebablUserProfile.fromJson(Map<String, dynamic> json) {
    final rawPosts = _profileValue(json, 'posts');
    if (rawPosts is! List) {
      throw const FormatException('The profile response field "posts" is missing or invalid.');
    }

    return MebablUserProfile(
      accountId: _profileRequiredString(json, 'accountId'),
      username: _profileRequiredString(json, 'username'),
      displayName: _profileRequiredString(json, 'displayName'),
      bio: _profileOptionalString(json, 'bio'),
      headline: _profileOptionalString(json, 'headline'),
      websiteUrl: _profileOptionalString(json, 'websiteUrl'),
      location: _profileOptionalString(json, 'location'),
      avatarUrl: _profileOptionalString(json, 'avatarUrl'),
      coverUrl: _profileOptionalString(json, 'coverUrl'),
      isPrivateAccount: _profileBool(json, 'isPrivateAccount'),
      isOwnProfile: _profileBool(json, 'isOwnProfile'),
      isFollowing: _profileBool(json, 'isFollowing'),
      hasPendingFollowRequest: _profileBool(json, 'hasPendingFollowRequest'),
      canViewPosts: _profileBool(json, 'canViewPosts'),
      canViewFollowers: _profileBool(json, 'canViewFollowers'),
      canViewFollowing: _profileBool(json, 'canViewFollowing'),
      followersCount: _profileInt(json, 'followersCount'),
      followingCount: _profileInt(json, 'followingCount'),
      visiblePostsCount: _profileInt(json, 'visiblePostsCount'),
      joinedAtUtc: _profileDateTime(json, 'joinedAtUtc'),
      posts: List.unmodifiable(
        rawPosts.map((item) => SocialPost.fromJson(_profileAsMap(item, 'post'))),
      ),
      hasMorePosts: _profileBool(json, 'hasMorePosts'),
    );
  }
}

/// Result returned by profile update and avatar/cover operations.
class MebablMyProfile {
  final String userId;
  final String username;
  final String displayName;
  final String? bio;
  final String? headline;
  final String? websiteUrl;
  final String? location;
  final String? avatarUrl;
  final String? coverUrl;
  final DateTime updatedAtUtc;

  const MebablMyProfile({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.updatedAtUtc,
    this.bio,
    this.headline,
    this.websiteUrl,
    this.location,
    this.avatarUrl,
    this.coverUrl,
  });

  factory MebablMyProfile.fromJson(Map<String, dynamic> json) => MebablMyProfile(
        userId: _profileRequiredString(json, 'userId'),
        username: _profileRequiredString(json, 'username'),
        displayName: _profileRequiredString(json, 'displayName'),
        bio: _profileOptionalString(json, 'bio'),
        headline: _profileOptionalString(json, 'headline'),
        websiteUrl: _profileOptionalString(json, 'websiteUrl'),
        location: _profileOptionalString(json, 'location'),
        avatarUrl: _profileOptionalString(json, 'avatarUrl'),
        coverUrl: _profileOptionalString(json, 'coverUrl'),
        updatedAtUtc: _profileDateTime(json, 'updatedAtUtc'),
      );
}

Object? _profileValue(Map<String, dynamic> json, String key) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];

String _profileRequiredString(Map<String, dynamic> json, String key) {
  final value = _profileValue(json, key);
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('The profile response field "$key" is missing or invalid.');
}

String? _profileOptionalString(Map<String, dynamic> json, String key) {
  final value = _profileValue(json, key);
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('The profile response field "$key" must be a string or null.');
}

bool _profileBool(Map<String, dynamic> json, String key) {
  final value = _profileValue(json, key);
  if (value is bool) return value;
  throw FormatException('The profile response field "$key" must be a boolean.');
}

int _profileInt(Map<String, dynamic> json, String key) {
  final value = _profileValue(json, key);
  if (value is num) return value.toInt();
  throw FormatException('The profile response field "$key" must be a number.');
}

DateTime _profileDateTime(Map<String, dynamic> json, String key) {
  final value = _profileValue(json, key);
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toUtc();
  }
  throw FormatException('The profile response field "$key" must be an ISO-8601 date.');
}

Map<String, dynamic> _profileAsMap(Object? value, String fieldName) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('The profile response $fieldName is invalid.');
}
