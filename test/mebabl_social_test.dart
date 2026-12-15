import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_social/mebabl_social.dart';

void main() {
  group('Reaction', () {
    test('parses and serializes the API response', () {
      final reaction = Reaction.fromJson({
        'id': 'reaction-1',
        'postId': 'post-1',
        'accountId': 'account-1',
        'type': 'Like',
        'createdAt': '2026-09-18T10:00:00Z',
      });

      expect(reaction.id, 'reaction-1');
      expect(reaction.postId, 'post-1');
      expect(reaction.type, SocialReactionType.like);
      expect(reaction.accountId, 'account-1');
      expect(reaction.toJson()['accountId'], 'account-1');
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
        'isDeleted': false,
      });

      expect(comment.id, 'comment-1');
      expect(comment.text, 'Hello');
      expect(comment.parentCommentId, isNull);
      expect(comment.updatedAt, isNull);
      expect(comment.isDeleted, isFalse);
      expect(comment.ownerAccountId, 'user-1');
      expect(comment.toJson().containsKey('ownerAccountId'), isTrue);
      expect(comment.toJson().containsKey('ownerId'), isFalse);
    });

    test('preserves parentCommentId and deleted state from the API', () {
      final comment = Comment.fromJson({
        'id': 'reply-1',
        'postId': 'post-1',
        'ownerId': 'user-2',
        'parentCommentId': 'comment-1',
        'text': '',
        'createdAt': '2026-09-18T10:05:00Z',
        'updatedAt': '2026-09-18T10:06:00Z',
        'isDeleted': true,
      });

      expect(comment.parentCommentId, 'comment-1');
      expect(comment.isDeleted, isTrue);
      expect(comment.toJson()['isDeleted'], isTrue);
    });

    test('defaults isDeleted to false for older responses', () {
      final comment = Comment.fromJson({
        'id': 'comment-legacy',
        'postId': 'post-1',
        'ownerId': 'user-1',
        'text': 'Legacy response',
        'createdAt': '2026-09-18T10:00:00Z',
      });

      expect(comment.isDeleted, isFalse);
      expect(comment.reactionCount, 0);
      expect(comment.myReaction, isNull);
    });

    test('parses comment reaction aggregates when returned by the API', () {
      final comment = Comment.fromJson({
        'id': 'comment-with-reactions',
        'postId': 'post-1',
        'ownerId': 'user-1',
        'text': 'Hello',
        'createdAt': '2026-09-18T10:00:00Z',
        'reactionCount': 7,
        'myReaction': 'Love',
      });

      expect(comment.reactionCount, 7);
      expect(comment.myReaction, 'Love');
      expect(comment.toJson()['reactionCount'], 7);
    });
  });

  group('SocialCommentTree', () {
    Comment makeComment({
      required String id,
      String? parentId,
      required int minute,
      bool deleted = false,
    }) {
      return Comment(
        id: id,
        postId: 'post-1',
        ownerAccountId: 'account-1',
        parentCommentId: parentId,
        text: deleted ? '' : id,
        createdAt: DateTime.utc(2026, 9, 18, 10, minute),
        isDeleted: deleted,
      );
    }

    test('builds recursive replies from a flat collection', () {
      final comments = [
        makeComment(id: 'root', minute: 0),
        makeComment(id: 'reply', parentId: 'root', minute: 1),
        makeComment(id: 'nested', parentId: 'reply', minute: 2),
      ];

      final tree = SocialCommentTree.fromComments(comments);

      expect(tree, hasLength(1));
      expect(tree.single.comment.id, 'root');
      expect(tree.single.replies.single.comment.id, 'reply');
      expect(tree.single.replies.single.replies.single.comment.id, 'nested');
    });

    test('keeps replies whose parent is not in the loaded page', () {
      final comments = [
        makeComment(id: 'reply', parentId: 'not-loaded', minute: 1),
      ];

      final tree = SocialCommentTree.fromComments(comments);

      expect(tree, hasLength(1));
      expect(tree.single.comment.id, 'reply');
    });

    test('does not discard deleted parent comments', () {
      final comments = [
        makeComment(id: 'root', minute: 0, deleted: true),
        makeComment(id: 'reply', parentId: 'root', minute: 1),
      ];

      final tree = SocialCommentTree.fromComments(comments);

      expect(tree.single.isDeleted, isTrue);
      expect(tree.single.replies.single.comment.id, 'reply');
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
