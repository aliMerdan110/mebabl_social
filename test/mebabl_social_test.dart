import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_social/mebabl_social.dart';

void main() {
  group('Reaction', () {
    test('parses and serializes the API response', () {
      final reaction = Reaction.fromJson({
        'id': 'reaction-1',
        'postId': 'post-1',
        'userId': 'user-1',
        'type': 'Like',
        'createdAt': '2026-09-18T10:00:00Z',
      });

      expect(reaction.id, 'reaction-1');
      expect(reaction.postId, 'post-1');
      expect(reaction.type, SocialReactionType.like);
      expect(reaction.toJson()['userId'], 'user-1');
    });
  });

  group('Comment', () {
    test('parses a top-level comment with a null parent', () {
      final comment = Comment.fromJson({
        'id': 'comment-1',
        'postId': 'post-1',
        'ownerId': 'user-1',
        'parentCommentId': null,
        'text': 'Hello',
        'createdAt': '2026-09-18T10:00:00Z',
        'updatedAt': null,
      });

      expect(comment.id, 'comment-1');
      expect(comment.text, 'Hello');
      expect(comment.parentCommentId, isNull);
      expect(comment.updatedAt, isNull);
    });

    test('preserves parentCommentId returned by the API', () {
      final comment = Comment.fromJson({
        'id': 'reply-1',
        'postId': 'post-1',
        'ownerId': 'user-2',
        'parentCommentId': 'comment-1',
        'text': 'Reply',
        'createdAt': '2026-09-18T10:05:00Z',
        'updatedAt': '2026-09-18T10:06:00Z',
      });

      expect(comment.parentCommentId, 'comment-1');
      expect(comment.toJson()['parentCommentId'], 'comment-1');
    });

    test('preserves the deleted-comment tombstone flag', () {
      final comment = Comment.fromJson({
        'id': 'comment-deleted',
        'postId': 'post-1',
        'ownerId': 'user-1',
        'parentCommentId': null,
        'text': '',
        'createdAt': '2026-09-18T10:00:00Z',
        'updatedAt': null,
        'isDeleted': true,
      });

      expect(comment.isDeleted, isTrue);
      expect(comment.toJson()['isDeleted'], isTrue);
    });
  });

  group('Share and repost', () {
    test('parses and serializes a share', () {
      final share = Share.fromJson({
        'id': 'share-1',
        'postId': 'post-1',
        'userId': 'user-1',
        'createdAt': '2026-09-18T10:00:00Z',
      });

      expect(share.id, 'share-1');
      expect(share.toJson()['postId'], 'post-1');
    });

    test('parses and serializes a repost', () {
      final repost = Repost.fromJson({
        'id': 'repost-1',
        'postId': 'post-1',
        'userId': 'user-1',
        'createdAt': '2026-09-18T10:00:00Z',
      });

      expect(repost.id, 'repost-1');
      expect(repost.toJson()['userId'], 'user-1');
    });
  });

  group('PostSocialStats', () {
    test('parses API counters and current-user flags', () {
      final stats = PostSocialStats.fromJson({
        'postId': 'post-1',
        'likes': 12,
        'comments': 4,
        'shares': 3,
        'reposts': 2,
        'liked': true,
        'reposted': false,
      });

      expect(stats.likes, 12);
      expect(stats.comments, 4);
      expect(stats.shares, 3);
      expect(stats.reposts, 2);
      expect(stats.liked, isTrue);
      expect(stats.reposted, isFalse);
    });
  });
}
