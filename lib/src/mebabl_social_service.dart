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

/// Authenticated client for Mebabl's Social API.
///
/// The supplied [MebablCore] instance provides the configured base URL,
/// application authentication, token handling, and HTTP transport.
class MebablSocialService {
  static const int maximumPageSize = 100;
  static const int maximumPostIdsPerStatsRequest = 100;
  static const int maximumCommentLength = 5000;
  static const int maximumReactionTypeLength = 50;

  static const String _basePath = '/api/sdk/social';
  static final RegExp _guidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final MebablCore core;

  MebablSocialService({required this.core});

  /// Creates or updates the authenticated user's reaction to [postId].
  ///
  /// Use [SocialReactionType.like] for a like included in the likes counter.
  Future<Reaction> react(
    String postId, {
    String type = SocialReactionType.like,
  }) async {
    _validateId(postId, 'postId');
    final normalizedType = type.trim();

    if (normalizedType.isEmpty ||
        normalizedType.length > maximumReactionTypeLength ||
        normalizedType.runes.any(
          (rune) => rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f),
        )) {
      throw ArgumentError.value(type, 'type', 'Invalid reaction type.');
    }

    final response = await core.http.post(
      '$_basePath/posts/$postId/reactions',
      data: {'type': normalizedType},
    );

    return Reaction.fromJson(_asJsonObject(response.data, 'reaction'));
  }

  /// Removes the authenticated user's reaction from [postId].
  ///
  /// The operation is idempotent on the server.
  Future<void> removeReaction(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete('$_basePath/posts/$postId/reactions');
  }

  /// Returns all reactions currently returned by the API for [postId].
  ///
  /// The current backend endpoint does not expose pagination for reactions.
  Future<List<Reaction>> getReactions(String postId) async {
    _validateId(postId, 'postId');

    final response = await core.http.get(
      '$_basePath/posts/$postId/reactions',
    );

    return _asJsonObjectList(response.data, 'reactions')
        .map(Reaction.fromJson)
        .toList(growable: false);
  }

  /// Creates a comment or a nested reply on [postId].
  ///
  /// When [parentCommentId] is supplied, the backend validates that the
  /// parent belongs to the same post and application.
  Future<Comment> createComment(
    String postId, {
    required String text,
    String? parentCommentId,
  }) async {
    _validateId(postId, 'postId');
    if (parentCommentId != null) {
      _validateId(parentCommentId, 'parentCommentId');
    }
    final normalizedText = _validateCommentText(text);

    final response = await core.http.post(
      '$_basePath/posts/$postId/comments',
      data: {
        'text': normalizedText,
        if (parentCommentId != null) 'parentCommentId': parentCommentId,
      },
    );

    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  /// Returns a page of comments for [postId].
  Future<List<Comment>> getComments(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(postId, 'postId');
    _validatePagination(page: page, pageSize: pageSize);

    final response = await core.http.get(
      '$_basePath/posts/$postId/comments',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
    );

    return _asJsonObjectList(response.data, 'comments')
        .map(Comment.fromJson)
        .toList(growable: false);
  }

  /// Updates a comment owned by the authenticated user or an authorized
  /// moderator.
  ///
  /// This uses PUT because the public Mebabl Core HTTP client exposes PUT,
  /// while the current Social API route is PATCH. Add the documented PUT
  /// attribute to the server action to keep this SDK compatible.
  Future<Comment> updateComment(
    String commentId, {
    required String text,
  }) async {
    _validateId(commentId, 'commentId');
    final normalizedText = _validateCommentText(text);

    final response = await core.http.put(
      '$_basePath/comments/$commentId',
      data: {'text': normalizedText},
    );

    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  /// Deletes a comment. The server enforces ownership and moderation rules.
  Future<void> deleteComment(String commentId) async {
    _validateId(commentId, 'commentId');
    await core.http.delete('$_basePath/comments/$commentId');
  }

  /// Records a share event for [postId].
  ///
  /// This endpoint records social analytics. It does not send the post to an
  /// in-app chat conversation or invoke the device share sheet.
  Future<Share> share(String postId) async {
    _validateId(postId, 'postId');

    final response = await core.http.post(
      '$_basePath/posts/$postId/shares',
    );

    return Share.fromJson(_asJsonObject(response.data, 'share'));
  }

  /// Creates a repost of [postId] in the authenticated user's social activity.
  ///
  /// The operation is idempotent on the backend.
  Future<Repost> repost(String postId) async {
    _validateId(postId, 'postId');

    final response = await core.http.post(
      '$_basePath/posts/$postId/reposts',
    );

    return Repost.fromJson(_asJsonObject(response.data, 'repost'));
  }

  /// Removes the authenticated user's repost of [postId].
  ///
  /// The backend treats removing a missing repost as an idempotent operation.
  Future<void> removeRepost(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete('$_basePath/posts/$postId/reposts');
  }

  /// Returns aggregated statistics for between 1 and 100 unique post IDs.
  ///
  /// The returned [PostSocialStats.liked] and [PostSocialStats.reposted]
  /// values describe the authenticated user, not global state.
  Future<List<PostSocialStats>> getPostStats(List<String> postIds) async {
    final normalizedIds = postIds.map((id) => id.trim()).toSet().toList();

    // Preserve the package's original no-op behavior for an empty batch.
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
      queryParameters: {
        // The current controller binds a comma-separated string.
        'postIds': normalizedIds.join(','),
      },
    );

    return _asJsonObjectList(response.data, 'post statistics')
        .map(PostSocialStats.fromJson)
        .toList(growable: false);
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

  static void _validatePagination({
    required int page,
    required int pageSize,
  }) {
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

    return value.map((item) => _asJsonObject(item, responseName)).toList(
          growable: false,
        );
  }
}
