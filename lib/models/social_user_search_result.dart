/// Public-safe user discovery result returned by GET /api/sdk/social/users/search.
/// The backend intentionally omits email and authentication/account secrets.
class SocialUserSearchResult {
  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final bool isPrivateAccount;
  final bool isFollowing;
  final bool hasPendingFollowRequest;

  const SocialUserSearchResult({
    required this.userId,
    required this.username,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.isPrivateAccount = false,
    this.isFollowing = false,
    this.hasPendingFollowRequest = false,
  });

  factory SocialUserSearchResult.fromJson(Map<String, dynamic> json) {
    String requiredText(String key) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value;
      throw FormatException('Expected a non-empty $key in user search result.');
    }

    String? optionalText(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is String) return value;
      throw FormatException('Expected $key to be a string or null.');
    }

    return SocialUserSearchResult(
      userId: requiredText('userId'),
      username: requiredText('username'),
      displayName: optionalText('displayName'),
      avatarUrl: optionalText('avatarUrl'),
      bio: optionalText('bio'),
      isPrivateAccount: json['isPrivateAccount'] == true,
      isFollowing: json['isFollowing'] == true,
      hasPendingFollowRequest: json['hasPendingFollowRequest'] == true,
    );
  }

  String get displayLabel =>
      (displayName?.trim().isNotEmpty == true) ? displayName!.trim() : username;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'displayName': displayName,
        'avatarUrl': avatarUrl,
        'bio': bio,
        'isPrivateAccount': isPrivateAccount,
        'isFollowing': isFollowing,
        'hasPendingFollowRequest': hasPendingFollowRequest,
      };
}
