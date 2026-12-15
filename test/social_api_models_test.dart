import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_social/mebabl_social.dart';

void main() {
  group('SocialPost', () {
    test('parses the Social PostDto and attachment contract', () {
      final post = SocialPost.fromJson({
        'id': '10000000-0000-0000-0000-000000000001',
        'ownerAccountId': '20000000-0000-0000-0000-000000000001',
        'text': 'Hello #Babilo',
        'createdAt': '2026-11-24T10:00:00Z',
        'visibility': 'Followers',
        'attachments': [
          {
            'id': '30000000-0000-0000-0000-000000000001',
            'type': 'Image',
            'order': 0,
            'name': 'photo.jpg',
            'contentType': 'image/jpeg',
            'size': 1200,
            'isPublic': false,
            'createdAt': '2026-11-24T10:00:00Z',
            'mediaAssetId': '30000000-0000-0000-0000-000000000002',
          },
        ],
      });

      expect(post.visibility, 'Followers');
      expect(post.ownerAccountId, '20000000-0000-0000-0000-000000000001');
      expect(post.toJson().containsKey('ownerAccountId'), isTrue);
      expect(post.toJson().containsKey('ownerId'), isFalse);
      expect(post.attachments.single.name, 'photo.jpg');
      expect(post.attachments.single.isProjectMedia, isTrue);
      expect(
        post.attachments.single.mediaAssetId,
        '30000000-0000-0000-0000-000000000002',
      );
      expect(post.toJson()['attachments'], hasLength(1));
      expect(
        post.toJson()['attachments'][0].containsKey('storageFileId'),
        isFalse,
      );
      expect(post.toJson()['attachments'][0].containsKey('url'), isFalse);
    });
  });

  group('SocialFeedPage', () {
    test('parses the cursor response envelope and Account-owned posts', () {
      final page = SocialFeedPage.fromJson({
        'items': [
          {
            'id': '10000000-0000-0000-0000-000000000001',
            'ownerAccountId': '20000000-0000-0000-0000-000000000001',
            'text': 'Feed item',
            'createdAt': '2026-12-13T10:00:00Z',
            'visibility': 'Public',
            'attachments': [],
          },
        ],
        'nextCursor': 'opaque-cursor-value',
        'hasMore': true,
      });

      expect(page.items, hasLength(1));
      expect(
        page.items.single.ownerAccountId,
        '20000000-0000-0000-0000-000000000001',
      );
      expect(page.nextCursor, 'opaque-cursor-value');
      expect(page.hasMore, isTrue);
    });
  });

  group('SocialPostAttachment', () {
    test(
      'never exposes server content URLs; delivery is resolved from MediaAsset ID',
      () {
        final attachment = SocialPostAttachment.fromJson({
          'id': '30000000-0000-0000-0000-000000000003',
          'type': 'Image',
          'order': 0,
          'name': 'photo.jpg',
          'contentType': 'image/jpeg',
          'size': 64,
          'isPublic': true,
          'createdAt': '2026-11-24T10:00:00Z',
          'mediaAssetId': '40000000-0000-0000-0000-000000000001',
          'url': '/api/sdk/media/40000000-0000-0000-0000-000000000001/content',
        });

        expect(attachment.isProjectMedia, isTrue);
        expect(attachment.mediaAssetId, '40000000-0000-0000-0000-000000000001');
        expect(attachment.toJson().containsKey('url'), isFalse);
        expect(attachment.toJson().containsKey('path'), isFalse);
        expect(attachment.toJson().containsKey('storageFileId'), isFalse);
      },
    );

    test('keeps historical metadata without a legacy delivery fallback', () {
      final attachment = SocialPostAttachment.fromJson({
        'id': '30000000-0000-0000-0000-000000000004',
        'type': 'File',
        'order': 0,
        'name': 'archive.pdf',
        'contentType': 'application/pdf',
        'size': 64,
        'isPublic': false,
        'createdAt': '2026-11-24T10:00:00Z',
        'mediaAssetId': null,
      });

      expect(attachment.isProjectMedia, isFalse);
      expect(attachment.toJson().containsKey('url'), isFalse);
      expect(attachment.toJson().containsKey('path'), isFalse);
    });
  });

  group('Follow graph models', () {
    test('parses accepted and pending follow states', () {
      final result = FollowResult.fromJson({
        'followId': '10000000-0000-0000-0000-000000000001',
        'followerAccountId': '20000000-0000-0000-0000-000000000001',
        'followedAccountId': '30000000-0000-0000-0000-000000000001',
        'status': 'Pending',
        'createdAt': '2026-11-24T10:00:00Z',
      });
      expect(result.isPending, isTrue);
      expect(result.isAccepted, isFalse);
      expect(result.followerAccountId, '20000000-0000-0000-0000-000000000001');
      expect(result.toJson().containsKey('followerAccountId'), isTrue);
      expect(result.toJson().containsKey('followerUserId'), isFalse);
    });

    test('parses follow request, connection, graph stats and muted user', () {
      final request = FollowRequest.fromJson({
        'followId': '10000000-0000-0000-0000-000000000001',
        'requesterUserId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': null,
        'avatarUrl': null,
        'requestedAtUtc': '2026-11-24T10:00:00Z',
      });
      expect(request.username, 'sam');

      final connection = SocialConnectionUser.fromJson({
        'accountId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': 'Sam',
        'avatarUrl': null,
        'followedAtUtc': '2026-11-24T10:00:00Z',
      });
      expect(connection.displayName, 'Sam');

      final stats = SocialGraphStats.fromJson({
        'followersCount': 10,
        'followingCount': 5,
        'isFollowing': true,
        'hasPendingFollowRequest': false,
        'isPrivateAccount': true,
      });
      expect(stats.followersCount, 10);
      expect(stats.isPrivateAccount, isTrue);

      final muted = MutedUser.fromJson({
        'accountId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': null,
        'avatarUrl': null,
        'mutedAtUtc': '2026-11-24T10:00:00Z',
      });
      expect(muted.accountId, connection.accountId);
    });
  });

  group('Privacy and mentions', () {
    test('parses privacy audience settings', () {
      final privacy = UserPrivacy.fromJson({
        'isPrivateAccount': true,
        'allowCommentsFrom': 'Followers',
        'allowMentionsFrom': 'Nobody',
        'showFollowersList': false,
        'showFollowingList': true,
        'updatedAtUtc': '2026-11-24T10:00:00Z',
      });
      expect(privacy.allowCommentsFrom, SocialAudience.followers);
      expect(privacy.allowMentionsFrom, SocialAudience.nobody);
      expect(privacy.showFollowersList, isFalse);
    });

    test('parses mention inbox metadata', () {
      final mention = SocialMention.fromJson({
        'id': '10000000-0000-0000-0000-000000000001',
        'mentioningUserId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': 'Sam',
        'avatarUrl': null,
        'postId': '30000000-0000-0000-0000-000000000001',
        'commentId': null,
        'contentExcerpt': 'Hello @sam',
        'isRead': false,
        'createdAtUtc': '2026-11-24T10:00:00Z',
        'readAtUtc': null,
      });
      expect(mention.contentExcerpt, 'Hello @sam');
      expect(mention.isRead, isFalse);
      expect(mention.readAtUtc, isNull);
    });
  });

  group('Hashtags', () {
    test('parses hashtag metrics', () {
      final hashtag = SocialHashtag.fromJson({
        'name': 'بابل',
        'normalizedName': 'بابل',
        'postCount': 3,
        'commentCount': 2,
        'usageCount': 5,
        'lastUsedAtUtc': '2026-11-24T10:00:00Z',
      });
      expect(hashtag.usageCount, hashtag.postCount + hashtag.commentCount);
      expect(hashtag.name, 'بابل');
    });
  });

  group('Comment reactions', () {
    test('parses comment reaction and supported values', () {
      final reaction = CommentReaction.fromJson({
        'id': '10000000-0000-0000-0000-000000000001',
        'commentId': '20000000-0000-0000-0000-000000000001',
        'accountId': '30000000-0000-0000-0000-000000000001',
        'type': 'Haha',
        'createdAt': '2026-11-24T10:00:00Z',
      });
      expect(reaction.type, SocialCommentReactionType.haha);
      expect(reaction.accountId, '30000000-0000-0000-0000-000000000001');
      expect(reaction.toJson().containsKey('accountId'), isTrue);
      expect(reaction.toJson().containsKey('userId'), isFalse);
      expect(SocialCommentReactionType.values, contains('Haha'));
    });
  });

  group('Bookmarks', () {
    test('parses bookmark confirmation', () {
      final bookmark = Bookmark.fromJson({
        'id': '10000000-0000-0000-0000-000000000001',
        'postId': '20000000-0000-0000-0000-000000000001',
        'createdAt': '2026-11-24T10:00:00Z',
      });
      expect(bookmark.postId, '20000000-0000-0000-0000-000000000001');
    });
  });

  group('Polls', () {
    test('preserves hidden result nullability and user vote state', () {
      final poll = SocialPoll.fromJson({
        'id': '10000000-0000-0000-0000-000000000001',
        'postId': '20000000-0000-0000-0000-000000000001',
        'question': 'Which feature?',
        'allowsMultipleChoices': false,
        'allowVoteChanges': true,
        'hideResultsUntilVoted': true,
        'isClosed': false,
        'closesAtUtc': null,
        'createdAt': '2026-11-24T10:00:00Z',
        'totalVotes': null,
        'hasVoted': false,
        'canVote': true,
        'options': [
          {
            'id': '30000000-0000-0000-0000-000000000001',
            'text': 'Stories',
            'displayOrder': 0,
            'voteCount': null,
            'percentage': null,
            'isSelected': false,
          },
          {
            'id': '40000000-0000-0000-0000-000000000001',
            'text': 'Live',
            'displayOrder': 1,
            'voteCount': null,
            'percentage': null,
            'isSelected': false,
          },
        ],
      });

      expect(poll.canVote, isTrue);
      expect(poll.totalVotes, isNull);
      expect(poll.options.first.voteCount, isNull);
      expect(poll.options.first.percentage, isNull);
    });
  });
  group('User discovery', () {
    test('parses only the public-safe SearchUsers result DTO', () {
      final user = SocialUserSearchResult.fromJson({
        'userId': '20000000-0000-0000-0000-000000000001',
        'username': 'sam',
        'displayName': 'Sam',
        'avatarUrl':
            '/api/sdk/media/50000000-0000-0000-0000-000000000001/content',
        'bio': 'Hello',
        'isPrivateAccount': true,
        'isFollowing': false,
        'hasPendingFollowRequest': true,
      });

      expect(user.displayLabel, 'Sam');
      expect(user.isPrivateAccount, isTrue);
      expect(user.hasPendingFollowRequest, isTrue);
      expect(user.toJson().containsKey('email'), isFalse);
    });
  });
}
