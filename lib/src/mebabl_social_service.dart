import 'package:mebabl_core/mebabl_core.dart';
import 'package:mebabl_social/models/comment.dart';
import 'package:mebabl_social/models/reaction.dart';
import 'package:mebabl_social/models/repost.dart';
import 'package:mebabl_social/models/share.dart';
import 'package:mebabl_social/models/post_social_stats.dart';


class MebablSocialService {
  final MebablCore core;

  MebablSocialService({required this.core});

  Future<Reaction> react(String postId, {required String type}) async {
    final response = await core.http.post(
      '/api/sdk/social/posts/$postId/reactions',
      data: {'type': type},
    );

    return Reaction.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> removeReaction(String postId) async {
    await core.http.delete('/api/sdk/social/posts/$postId/reactions');
  }

  Future<List<Reaction>> getReactions(String postId) async {
    final response = await core.http.get(
      '/api/sdk/social/posts/$postId/reactions',
    );

    final data = response.data as List<dynamic>;

    return data
        .map((item) => Reaction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Comment> createComment(String postId, {required String text}) async {
    final response = await core.http.post(
      '/api/sdk/social/posts/$postId/comments',
      data: {'text': text},
    );

    return Comment.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Comment>> getComments(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await core.http.get(
      '/api/sdk/social/posts/$postId/comments',
      queryParameters: {'page': page, 'pageSize': pageSize},
    );

    final data = response.data as List<dynamic>;

    return data
        .map((item) => Comment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Comment> updateComment(
    String commentId, {
    required String text,
  }) async {
    final response = await core.http.patch(
      '/api/sdk/social/comments/$commentId',
      data: {'text': text},
    );

    return Comment.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteComment(String commentId) async {
    await core.http.delete('/api/sdk/social/comments/$commentId');
  }

  Future<Share> share(String postId) async {
    final response = await core.http.post(
      '/api/sdk/social/posts/$postId/shares',
    );

    return Share.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Repost> repost(String postId) async {
    final response = await core.http.post(
      '/api/sdk/social/posts/$postId/reposts',
    );

    return Repost.fromJson(response.data as Map<String, dynamic>);
  }


  // 

  Future<List<PostSocialStats>> getPostStats(
  List<String> postIds,
) async {
  if (postIds.isEmpty) {
    return const [];
  }

  final response = await core.http.get(
    '/api/sdk/social/posts/stats',
    queryParameters: {
      'postIds': postIds.join(','),
    },
  );

  final data = response.data as List<dynamic>;

  return data
      .map(
        (item) => PostSocialStats.fromJson(
          item as Map<String, dynamic>,
        ),
      )
      .toList();
}



}
