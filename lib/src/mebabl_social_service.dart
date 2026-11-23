import 'package:mebabl_core/mebabl_core.dart';

import 'package:mebabl_social/models/comment.dart';
import 'package:mebabl_social/models/post_social_stats.dart';
import 'package:mebabl_social/models/reaction.dart';
import 'package:mebabl_social/models/repost.dart';
import 'package:mebabl_social/models/share.dart';

/// Canonical reaction values understood by the Social API.
///
/// The backend's likes counter currently counts the exact value `Like`.
abstract final class SocialReactionType {
  static const String like = 'Like';
  static const String love = 'Love';
  static const String laugh = 'Laugh';
  static const String wow = 'Wow';
  static const String sad = 'Sad';
  static const String angry = 'Angry';
}

/// Authenticated client for the Mebabl Social API.
///
/// All routes in `/api/sdk/social` require the Application User JWT. The
/// service therefore explicitly selects [MebablAuthMode.user] for every call;
/// it never sends the public Application token to user-owned social actions.
class MebablSocialService {
  static const int maximumPageSize = 100;
  static const int maximumPostIdsPerStatsRequest = 100;
  static const int maximumCommentLength = 5000;
  static const int maximumReactionTypeLength = 32;

  static const String _basePath = '/api/sdk/social';
  static final RegExp _guidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final MebablCore core;

  MebablSocialService({required this.core});

  /// Creates or updates the authenticated user's reaction to [postId].
  ///
  /// The backend stores one active reaction per user and post. Calling this
  /// method with a different type changes that reaction rather than adding a
  /// second reaction by the same user.
  Future<Reaction> react(
    String postId, {
    String type = SocialReactionType.like,
  }) async {
    _validateId(postId, 'postId');
    final normalizedType = type.trim();

    if (normalizedType.isEmpty ||
        normalizedType.length > maximumReactionTypeLength ||
        normalizedType.runes.any(_isControlRune)) {
      throw ArgumentError.value(type, 'type', 'Invalid reaction type.');
    }

    final response = await core.http.post(
      '$_basePath/posts/$postId/reactions',
      data: {'type': normalizedType},
      authMode: MebablAuthMode.user,
    );

    return Reaction.fromJson(_asJsonObject(response.data, 'reaction'));
  }

  /// Removes the authenticated user's reaction from [postId].
  ///
  /// This operation is idempotent on the server.
  Future<void> removeReaction(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_basePath/posts/$postId/reactions',
      authMode: MebablAuthMode.user,
    );
  }

  /// Returns one page of reactions for [postId].
  ///
  /// The backend uses page-number pagination (page starts at 1) and accepts
  /// page sizes from 1 through 100. To load subsequent pages, increment
  /// [page] until an empty or shorter page is returned.
  Future<List<Reaction>> getReactions(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(postId, 'postId');
    _validatePagination(page: page, pageSize: pageSize);

    final response = await core.http.get(
      '$_basePath/posts/$postId/reactions',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );

    return _asJsonObjectList(
      response.data,
      'reactions',
    ).map(Reaction.fromJson).toList(growable: false);
  }

  /// Creates a top-level comment or a reply to [parentCommentId].
  ///
  /// The parent comment must belong to the same post. The backend validates
  /// this relationship and enforces the authenticated user's permissions.
  Future<Comment> createComment(
    String postId, {
    required String text,
    String? parentCommentId,
  }) async {
    _validateId(postId, 'postId');
    final normalizedText = _validateCommentText(text);
    final normalizedParentId = parentCommentId?.trim();
    if (normalizedParentId != null) {
      _validateId(normalizedParentId, 'parentCommentId');
    }

    final response = await core.http.post(
      '$_basePath/posts/$postId/comments',
      data: {
        'text': normalizedText,
        if (normalizedParentId != null)
          'parentCommentId': normalizedParentId,
      },
      authMode: MebablAuthMode.user,
    );

    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  /// Creates a reply to an existing comment.
  Future<Comment> replyToComment(
    String postId, {
    required String parentCommentId,
    required String text,
  }) {
    return createComment(
      postId,
      text: text,
      parentCommentId: parentCommentId,
    );
  }

  /// Returns a page of comments for [postId].
  ///
  /// Responses are flat. Use [SocialCommentTree.fromComments] to build a
  /// recursive comment tree from the comments loaded by the caller. When
  /// combining pages, pass the combined comments to the tree builder so
  /// replies whose parents are on other pages can be attached correctly.
  Future<List<Comment>> getComments(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(postId, 'postId');
    _validatePagination(page: page, pageSize: pageSize);

    final response = await core.http.get(
      '$_basePath/posts/$postId/comments',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );

    return _asJsonObjectList(
      response.data,
      'comments',
    ).map(Comment.fromJson).toList(growable: false);
  }

  /// Updates a comment owned by the authenticated user or an authorized
  /// moderator. This uses PATCH, matching `SdkSocialController`.
  Future<Comment> updateComment(
    String commentId, {
    required String text,
  }) async {
    _validateId(commentId, 'commentId');
    final normalizedText = _validateCommentText(text);

    final response = await core.http.patch(
      '$_basePath/comments/$commentId',
      data: {'text': normalizedText},
      authMode: MebablAuthMode.user,
    );

    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  /// Deletes a comment. The server enforces ownership and moderation rules.
  Future<void> deleteComment(String commentId) async {
    _validateId(commentId, 'commentId');
    await core.http.delete(
      '$_basePath/comments/$commentId',
      authMode: MebablAuthMode.user,
    );
  }

  /// Records a share event for [postId].
  ///
  /// This is an analytics/social share record. It does not send the post to a
  /// Chat conversation or invoke the operating system's share sheet.
  Future<Share> share(String postId) async {
    _validateId(postId, 'postId');

    final response = await core.http.post(
      '$_basePath/posts/$postId/shares',
      authMode: MebablAuthMode.user,
    );

    return Share.fromJson(_asJsonObject(response.data, 'share'));
  }

  /// Creates a repost of [postId] in the authenticated user's social activity.
  /// Repeating the operation returns the existing repost on the server.
  Future<Repost> repost(String postId) async {
    _validateId(postId, 'postId');

    final response = await core.http.post(
      '$_basePath/posts/$postId/reposts',
      authMode: MebablAuthMode.user,
    );

    return Repost.fromJson(_asJsonObject(response.data, 'repost'));
  }

  /// Removes the authenticated user's repost of [postId].
  ///
  /// The backend operation is idempotent and cannot remove another user's
  /// repost.
  Future<void> removeRepost(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_basePath/posts/$postId/reposts',
      authMode: MebablAuthMode.user,
    );
  }

  /// Returns aggregated statistics for between 1 and 100 unique post IDs.
  ///
  /// `liked` and `reposted` describe the authenticated user, not global state.
  Future<List<PostSocialStats>> getPostStats(List<String> postIds) async {
    final normalizedIds = postIds.map((id) => id.trim()).toSet().toList();

    if (normalizedIds.isEmpty) return const [];

    if (normalizedIds.length > maximumPostIdsPerStatsRequest) {
      throw ArgumentError.value(
        postIds,
        'postIds',
        'Provide no more than $maximumPostIdsPerStatsRequest unique post IDs.',
      );
    }

    for (final id in normalizedIds) {
      _validateId(id, 'postIds');
    }

    final response = await core.http.get(
      '$_basePath/posts/stats',
      queryParameters: {'postIds': normalizedIds.join(',')},
      authMode: MebablAuthMode.user,
    );

    return _asJsonObjectList(
      response.data,
      'post statistics',
    ).map(PostSocialStats.fromJson).toList(growable: false);
  }

  static bool _isControlRune(int rune) {
    return rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f);
  }

  static void _validateId(String value, String parameterName) {
    if (!_guidPattern.hasMatch(value)) {
      throw ArgumentError.value(
        value,
        parameterName,
        'A valid GUID identifier is required.',
      );
    }
  }

  static String _validateCommentText(String text) {
    final normalized = text.trim();

    if (normalized.isEmpty ||
        normalized.length > maximumCommentLength ||
        normalized.contains('\u0000')) {
      throw ArgumentError.value(
        text,
        'text',
        'Comment text must contain 1 to $maximumCommentLength characters.',
      );
    }

    return normalized;
  }

  static void _validatePagination({required int page, required int pageSize}) {
    if (page < 1 || pageSize < 1 || pageSize > maximumPageSize) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and '
        '$maximumPageSize.',
      );
    }
  }

  static Map<String, dynamic> _asJsonObject(
    dynamic value,
    String responseName,
  ) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    throw FormatException('Expected $responseName to be a JSON object.');
  }

  static List<Map<String, dynamic>> _asJsonObjectList(
    dynamic value,
    String responseName,
  ) {
    if (value is! List) {
      throw FormatException('Expected $responseName to be a JSON array.');
    }

    return value
        .map((item) => _asJsonObject(item, responseName))
        .toList(growable: false);
  }
}
