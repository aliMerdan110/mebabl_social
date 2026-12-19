import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_social/mebabl_social.dart';

void main() {
  group('MebablUserProfile', () {
    test('parses the Project Account profile and embedded post list', () {
      final profile = MebablUserProfile.fromJson({
        'accountId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': 'Sam',
        'bio': 'Hello',
        'headline': 'Builder',
        'websiteUrl': 'https://example.com',
        'location': 'Najaf',
        'avatarUrl': '/api/sdk/media/avatar/content',
        'coverUrl': null,
        'isPrivateAccount': false,
        'isOwnProfile': true,
        'isFollowing': false,
        'hasPendingFollowRequest': false,
        'canViewPosts': true,
        'canViewFollowers': true,
        'canViewFollowing': true,
        'followersCount': 5,
        'followingCount': 3,
        'visiblePostsCount': 1,
        'joinedAtUtc': '2026-12-18T10:00:00Z',
        'posts': [
          {
            'id': '10000000-0000-0000-0000-000000000001',
            'ownerId': '20000000-0000-0000-0000-000000000001',
            'ownerAccountId': '20000000-0000-0000-0000-000000000001',
            'text': 'Profile post',
            'createdAt': '2026-12-18T11:00:00Z',
            'visibility': 'Public',
            'attachments': [],
          },
        ],
        'hasMorePosts': true,
      });

      expect(profile.accountId, '20000000-0000-0000-0000-000000000001');
      expect(profile.displayName, 'Sam');
      expect(profile.posts, hasLength(1));
      expect(profile.posts.single.ownerAccountId, profile.accountId);
      expect(profile.hasMorePosts, isTrue);
      expect(profile.joinedAtUtc.isUtc, isTrue);
    });

    test('rejects a profile response without the posts array', () {
      expect(
        () => MebablUserProfile.fromJson({
          'accountId': '20000000-0000-0000-0000-000000000001',
        }),
        throwsFormatException,
      );
    });
  });

  group('MebablMyProfile', () {
    test('parses profile mutation response', () {
      final profile = MebablMyProfile.fromJson({
        'userId': '30000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': 'Sam Developer',
        'bio': null,
        'headline': 'Platform engineer',
        'websiteUrl': null,
        'location': 'Najaf',
        'avatarUrl': '/api/sdk/media/avatar/content',
        'coverUrl': null,
        'updatedAtUtc': '2026-12-18T12:00:00Z',
      });

      expect(profile.userId, '30000000-0000-0000-0000-000000000001');
      expect(profile.avatarUrl, '/api/sdk/media/avatar/content');
      expect(profile.coverUrl, isNull);
      expect(profile.updatedAtUtc.isUtc, isTrue);
    });
  });
}
