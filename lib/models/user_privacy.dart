/// Current privacy and interaction-audience settings for the signed-in user.
abstract final class SocialAudience {
  static const String everyone = 'Everyone';
  static const String followers = 'Followers';
  static const String nobody = 'Nobody';

  static const Set<String> values = {everyone, followers, nobody};
}

class UserPrivacy {
  final bool isPrivateAccount;
  final String allowCommentsFrom;
  final String allowMentionsFrom;
  final bool showFollowersList;
  final bool showFollowingList;
  final DateTime updatedAtUtc;

  const UserPrivacy({
    required this.isPrivateAccount,
    required this.allowCommentsFrom,
    required this.allowMentionsFrom,
    required this.showFollowersList,
    required this.showFollowingList,
    required this.updatedAtUtc,
  });

  factory UserPrivacy.fromJson(Map<String, dynamic> json) => UserPrivacy(
        isPrivateAccount: _boolean(json, 'isPrivateAccount'),
        allowCommentsFrom: _requiredString(json, 'allowCommentsFrom'),
        allowMentionsFrom: _requiredString(json, 'allowMentionsFrom'),
        showFollowersList: _boolean(json, 'showFollowersList'),
        showFollowingList: _boolean(json, 'showFollowingList'),
        updatedAtUtc: _requiredDateTime(json, 'updatedAtUtc'),
      );

  Map<String, dynamic> toJson() => {
        'isPrivateAccount': isPrivateAccount,
        'allowCommentsFrom': allowCommentsFrom,
        'allowMentionsFrom': allowMentionsFrom,
        'showFollowersList': showFollowersList,
        'showFollowingList': showFollowingList,
        'updatedAtUtc': updatedAtUtc.toIso8601String(),
      };
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

bool _boolean(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string.');
}
