import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_social/mebabl_social.dart';

void main() {
  test('Reaction parses JSON', () {
    final reaction = Reaction.fromJson({
      'id': 'reaction-1',
      'postId': 'post-1',
      'userId': 'user-1',
      'type': 'like',
      'createdAt': '2026-09-18T10:00:00Z',
    });

    expect(reaction.id, 'reaction-1');
    expect(reaction.postId, 'post-1');
    expect(reaction.type, 'like');
  });

  test('Comment parses JSON', () {
    final comment = Comment.fromJson({
      'id': 'comment-1',
      'postId': 'post-1',
      'ownerId': 'user-1',
      'text': 'Hello',
      'createdAt': '2026-09-18T10:00:00Z',
    });

    expect(comment.id, 'comment-1');
    expect(comment.text, 'Hello');
  });

  test('Share parses JSON', () {
    final share = Share.fromJson({
      'id': 'share-1',
      'postId': 'post-1',
      'userId': 'user-1',
      'createdAt': '2026-09-18T10:00:00Z',
    });

    expect(share.id, 'share-1');
  });

  test('Repost parses JSON', () {
    final repost = Repost.fromJson({
      'id': 'repost-1',
      'postId': 'post-1',
      'userId': 'user-1',
      'createdAt': '2026-09-18T10:00:00Z',
    });

    expect(repost.id, 'repost-1');
  });
}