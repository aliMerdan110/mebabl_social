import 'package:mebabl_core/mebabl_core.dart';
import 'package:mebabl_storage/mebabl_storage.dart';

import 'package:mebabl_social/models/bookmark.dart';
import 'package:mebabl_social/models/comment.dart';
import 'package:mebabl_social/models/comment_reaction.dart';
import 'package:mebabl_social/models/follow_request.dart';
import 'package:mebabl_social/models/follow_result.dart';
import 'package:mebabl_social/models/muted_user.dart';
import 'package:mebabl_social/models/post_social_stats.dart';
import 'package:mebabl_social/models/reaction.dart';
import 'package:mebabl_social/models/repost.dart';
import 'package:mebabl_social/models/share.dart';
import 'package:mebabl_social/models/social_connection_user.dart';
import 'package:mebabl_social/models/social_graph_stats.dart';
import 'package:mebabl_social/models/social_feed_page.dart';
import 'package:mebabl_social/models/social_hashtag.dart';
import 'package:mebabl_social/models/social_mention.dart';
import 'package:mebabl_social/models/social_poll.dart';
import 'package:mebabl_social/models/social_post.dart';
import 'package:mebabl_social/models/social_user_search_result.dart';
import 'package:mebabl_social/models/user_privacy.dart';

import 'mebabl_profile_service.dart';

/// Canonical reaction values understood by the post Social API.
///
/// The backend's aggregate `likes` counter counts the exact value `Like`.
abstract final class SocialReactionType {
  static const String like = 'Like';
  static const String love = 'Love';
  static const String laugh = 'Laugh';
  static const String wow = 'Wow';
  static const String sad = 'Sad';
  static const String angry = 'Angry';
}

/// Authenticated client for `/api/sdk/social`.
///
/// Mutations and user-owned reads always use the Application User JWT.
/// Endpoints explicitly protected by `ApplicationPublicOrUser` can optionally
/// use the public Application JWT by setting
/// [usePublicApplicationTokenForPublicReads] to true. The public token is
/// read-only and is never used for profile updates, follow, comment, bookmark,
/// vote, privacy or mention-inbox mutations.
class MebablSocialService {
  static const String defaultBasePath = '/api/sdk/social';
  static const String defaultContentBasePath = '/api/sdk/content/posts';
  static const int maximumPageSize = 100;
  static const int maximumHashtagPageSize = 50;
  static const int maximumPostIdsPerStatsRequest = 100;
  static const int maximumCommentLength = 5000;
  static const int maximumPostTextLength = 10000;
  static const int maximumReactionTypeLength = 32;
  static const int maximumPollOptions = 10;
  static const int maximumPollQuestionLength = 280;
  static const int maximumPollOptionLength = 100;

  static final RegExp _guidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final MebablCore core;
  final String basePath;
  final String contentBasePath;
  final bool usePublicApplicationTokenForPublicReads;
  final MebablStorageService _mediaService;
  final bool _ownsMediaService;

  /// Profile and avatar/cover APIs, sharing this service's Project Media client.
  late final MebablProfileService profiles = MebablProfileService(
    core: core,
    usePublicApplicationTokenForPublicReads: usePublicApplicationTokenForPublicReads,
    mediaService: _mediaService,
  );

  MebablSocialService({
    required this.core,
    this.basePath = defaultBasePath,
    this.contentBasePath = defaultContentBasePath,
    this.usePublicApplicationTokenForPublicReads = false,
    MebablStorageService? mediaService,
  }) : _mediaService = mediaService ?? MebablStorageService(core: core),
       _ownsMediaService = mediaService == null {
    _validateBasePath(basePath, 'basePath');
    _validateBasePath(contentBasePath, 'contentBasePath');
  }

  String get _path => _normalizeBasePath(basePath);
  String get _contentPath => _normalizeBasePath(contentBasePath);

  /// The unified Project Media service used by social attachment references.
  /// Inject a shared instance when the application already owns one.
  MebablStorageService get mediaService => _mediaService;

  /// Closes only the Media service created internally by this Social service.
  void dispose() {
    profiles.dispose();
    if (_ownsMediaService) _mediaService.dispose();
  }

  static void _validateBasePath(String value, String parameterName) {
    if (value.trim().isEmpty || !value.startsWith('/')) {
      throw ArgumentError.value(
        value,
        parameterName,
        '$parameterName must be a non-empty absolute API path.',
      );
    }
  }

  static String _normalizeBasePath(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;

  MebablAuthMode get _publicReadAuthMode =>
      usePublicApplicationTokenForPublicReads
      ? MebablAuthMode.application
      : MebablAuthMode.user;

  // ---------------------------------------------------------------------------
  // Posts and Project Media attachments
  // ---------------------------------------------------------------------------

  /// Creates a post using MediaAsset IDs uploaded through Project Media.
  ///
  /// Upload each file with [mediaService] first, wait for processing to finish,
  /// then pass the ready asset IDs here. The backend revalidates Project,
  /// Account ownership, moderation and processing state inside its transaction.
  Future<SocialPost> createPost({
    String? text,
    List<String> mediaAssetIds = const [],
    String visibility = SocialPostVisibility.public,
  }) async {
    final normalizedText = _normalizePostText(text);
    final normalizedMediaIds = _normalizeMediaAssetIds(mediaAssetIds);
    _validatePostVisibility(visibility);
    if (normalizedText == null && normalizedMediaIds.isEmpty) {
      throw ArgumentError(
        'A post must contain text or at least one media attachment.',
      );
    }

    final response = await core.http.post(
      _contentPath,
      data: {
        'text': normalizedText,
        'mediaAssetIds': normalizedMediaIds,
        'visibility': visibility,
      },
      authMode: MebablAuthMode.user,
    );
    return SocialPost.fromJson(_asJsonObject(response.data, 'post'));
  }

  /// Reads one post through the Content API's authoritative visibility checks.
  Future<SocialPost> getPost(String postId) async {
    _validateId(postId, 'postId');
    final response = await core.http.get(
      '$_contentPath/$postId',
      authMode: _publicReadAuthMode,
    );
    return SocialPost.fromJson(_asJsonObject(response.data, 'post'));
  }

  /// Lists posts visible to the current token under the backend's audience rules.
  Future<List<SocialPost>> getPosts({int page = 1, int pageSize = 20}) async {
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      _contentPath,
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'posts',
    ).map(SocialPost.fromJson).toList(growable: false);
  }

  /// Updates post text and/or visibility. Attachments are fixed at creation by
  /// the current backend contract; this method does not silently replace them.
  Future<SocialPost> updatePost(
    String postId, {
    required String? text,
    String? visibility,
  }) async {
    _validateId(postId, 'postId');
    final normalizedText = _normalizePostText(text);
    if (visibility != null) _validatePostVisibility(visibility);

    final response = await core.http.put(
      '$_contentPath/$postId',
      data: {'text': normalizedText, 'visibility': ?visibility},
      authMode: MebablAuthMode.user,
    );
    return SocialPost.fromJson(_asJsonObject(response.data, 'post'));
  }

  /// Soft-deletes the post. Its MediaAssets remain independently managed and
  /// can be deleted through Project Media once no active resources reference them.
  Future<void> deletePost(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_contentPath/$postId',
      authMode: MebablAuthMode.user,
    );
  }

  /// Creates a short-lived delivery link for an attachment's original or variant.
  ///
  /// The media delivery endpoint is public-token capable for assets that pass
  /// backend visibility and Storage Rules checks. No attachment URL is persisted.
  Future<MebablMediaDeliveryLink> createAttachmentDeliveryLink(
    SocialPostAttachment attachment, {
    MebablMediaVariantKind? variantKind,
    MebablAuthMode? authMode,
    @Deprecated('Use authMode: MebablAuthMode.application for public delivery.')
    bool? authenticated,
  }) {
    final mediaId = _requireAttachmentMediaId(attachment);
    final effectiveAuthMode =
        authMode ??
        (authenticated == null
            ? (usePublicApplicationTokenForPublicReads
                  ? MebablAuthMode.application
                  : MebablAuthMode.user)
            : authenticated
            ? MebablAuthMode.user
            : MebablAuthMode.application);

    return _mediaService.createDeliveryLink(
      mediaId: mediaId,
      variantKind: variantKind,
      authMode: effectiveAuthMode,
    );
  }

  static String _requireAttachmentMediaId(SocialPostAttachment attachment) {
    final mediaId = attachment.mediaAssetId?.trim();
    if (mediaId == null || mediaId.isEmpty) {
      throw StateError(
        'This attachment has no Project Media asset reference and cannot be delivered through Project Media.',
      );
    }
    _validateId(mediaId, 'mediaAssetId');
    return mediaId;
  }

  static List<String> _normalizeMediaAssetIds(List<String> values) {
    final uniqueIds = <String>{};
    for (final value in values) {
      final normalized = value.trim();
      _validateId(normalized, 'mediaAssetIds');
      uniqueIds.add(normalized);
    }
    return uniqueIds.toList(growable: false);
  }

  static String? _normalizePostText(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.trim();
    if (normalized.length > maximumPostTextLength) {
      throw ArgumentError.value(
        value,
        'text',
        'Post text cannot exceed $maximumPostTextLength characters.',
      );
    }
    return normalized;
  }

  static void _validatePostVisibility(String value) {
    if (!SocialPostVisibility.values.contains(value)) {
      throw ArgumentError.value(
        value,
        'visibility',
        'Unsupported post visibility.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Post reactions, comments, shares and reposts
  // ---------------------------------------------------------------------------

  /// Creates or updates the authenticated user's reaction to [postId].
  Future<Reaction> react(
    String postId, {
    String type = SocialReactionType.like,
  }) async {
    _validateId(postId, 'postId');
    final normalizedType = _validateReactionType(type);
    final response = await core.http.post(
      '$_path/posts/$postId/reactions',
      data: {'type': normalizedType},
      authMode: MebablAuthMode.user,
    );
    return Reaction.fromJson(_asJsonObject(response.data, 'reaction'));
  }

  /// Removes the authenticated user's reaction from [postId].
  Future<void> removeReaction(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_path/posts/$postId/reactions',
      authMode: MebablAuthMode.user,
    );
  }

  /// Lists reactions. This endpoint accepts either a User JWT or public token.
  Future<List<Reaction>> getReactions(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(postId, 'postId');
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/posts/$postId/reactions',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'reactions',
    ).map(Reaction.fromJson).toList(growable: false);
  }

  /// Creates a top-level comment or reply to [parentCommentId].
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
      '$_path/posts/$postId/comments',
      data: {'text': normalizedText, 'parentCommentId': ?normalizedParentId},
      authMode: MebablAuthMode.user,
    );
    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  /// Creates a reply to an existing comment.
  Future<Comment> replyToComment(
    String postId, {
    required String parentCommentId,
    required String text,
  }) => createComment(postId, text: text, parentCommentId: parentCommentId);

  /// Lists comments. This endpoint accepts either a User JWT or public token.
  Future<List<Comment>> getComments(
    String postId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(postId, 'postId');
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/posts/$postId/comments',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'comments',
    ).map(Comment.fromJson).toList(growable: false);
  }

  /// Updates a comment owned by the authenticated user or authorized moderator.
  Future<Comment> updateComment(
    String commentId, {
    required String text,
  }) async {
    _validateId(commentId, 'commentId');
    final response = await core.http.patch(
      '$_path/comments/$commentId',
      data: {'text': _validateCommentText(text)},
      authMode: MebablAuthMode.user,
    );
    return Comment.fromJson(_asJsonObject(response.data, 'comment'));
  }

  Future<void> deleteComment(String commentId) async {
    _validateId(commentId, 'commentId');
    await core.http.delete(
      '$_path/comments/$commentId',
      authMode: MebablAuthMode.user,
    );
  }

  /// Records a share event. It does not send a Chat message or open a native
  /// share sheet; those are separate app flows.
  Future<Share> share(String postId) async {
    _validateId(postId, 'postId');
    final response = await core.http.post(
      '$_path/posts/$postId/shares',
      authMode: MebablAuthMode.user,
    );
    return Share.fromJson(_asJsonObject(response.data, 'share'));
  }

  Future<Repost> repost(String postId) async {
    _validateId(postId, 'postId');
    final response = await core.http.post(
      '$_path/posts/$postId/reposts',
      authMode: MebablAuthMode.user,
    );
    return Repost.fromJson(_asJsonObject(response.data, 'repost'));
  }

  Future<void> removeRepost(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_path/posts/$postId/reposts',
      authMode: MebablAuthMode.user,
    );
  }

  /// Reads aggregate counters and viewer-specific state such as `liked`.
  /// This endpoint must use the User JWT; an Application token can return
  /// global counts but cannot identify the current viewer's reaction.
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
      '$_path/posts/stats',
      queryParameters: {'postIds': normalizedIds.join(',')},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'post statistics',
    ).map(PostSocialStats.fromJson).toList(growable: false);
  }

  /// Gets the authenticated user's chronological feed using the backend's
  /// opaque cursor contract. This route requires the Application User JWT.
  /// Pass the previous page's [SocialFeedPage.nextCursor] as [cursor].
  Future<SocialFeedPage> getFeed({String? cursor, int pageSize = 20}) async {
    if (pageSize < 1 || pageSize > maximumPageSize) {
      throw ArgumentError.value(
        pageSize,
        'pageSize',
        'pageSize must be between 1 and $maximumPageSize.',
      );
    }
    final normalizedCursor = cursor?.trim();
    if (normalizedCursor != null && normalizedCursor.isEmpty) {
      throw ArgumentError.value(cursor, 'cursor', 'Cursor must not be empty.');
    }
    final response = await core.http.get(
      '$_path/feed',
      queryParameters: {
        ...?(normalizedCursor == null ? null : {'cursor': normalizedCursor}),
        'pageSize': pageSize,
      },
      authMode: MebablAuthMode.user,
    );
    return SocialFeedPage.fromJson(
      _asJsonObject(response.data, 'social feed page'),
    );
  }

  // ---------------------------------------------------------------------------
  // Comment reactions
  // ---------------------------------------------------------------------------

  Future<CommentReaction> reactToComment(
    String commentId, {
    String type = SocialCommentReactionType.like,
  }) async {
    _validateId(commentId, 'commentId');
    final normalizedType = _validateReactionType(type);
    if (!SocialCommentReactionType.values.contains(normalizedType)) {
      throw ArgumentError.value(
        type,
        'type',
        'Unsupported comment reaction type.',
      );
    }
    final response = await core.http.post(
      '$_path/comments/$commentId/reactions',
      data: {'type': normalizedType},
      authMode: MebablAuthMode.user,
    );
    return CommentReaction.fromJson(
      _asJsonObject(response.data, 'comment reaction'),
    );
  }

  Future<void> removeCommentReaction(String commentId) async {
    _validateId(commentId, 'commentId');
    await core.http.delete(
      '$_path/comments/$commentId/reactions',
      authMode: MebablAuthMode.user,
    );
  }

  /// Lists comment reactions. This endpoint accepts either token policy.
  Future<List<CommentReaction>> getCommentReactions(
    String commentId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(commentId, 'commentId');
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/comments/$commentId/reactions',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'comment reactions',
    ).map(CommentReaction.fromJson).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Follow graph, requests, graph statistics and mute
  // ---------------------------------------------------------------------------

  /// Searches public-safe application-user projections for discovery and
  /// starting direct conversations. This endpoint always requires a User JWT.
  Future<List<SocialUserSearchResult>> searchUsers(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2 ||
        normalizedQuery.length > 80 ||
        normalizedQuery.runes.any(_isControlRune)) {
      throw ArgumentError.value(
        query,
        'query',
        'Search text must contain 2 to 80 printable characters.',
      );
    }
    if (page < 1 || pageSize < 1 || pageSize > 50) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and 50.',
      );
    }
    final response = await core.http.get(
      '$_path/users/search',
      queryParameters: {
        'q': normalizedQuery,
        'page': page,
        'pageSize': pageSize,
      },
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'user search results',
    ).map(SocialUserSearchResult.fromJson).toList(growable: false);
  }

  Future<FollowResult> followUser(String targetAccountId) async {
    _validateId(targetAccountId, 'targetAccountId');
    final response = await core.http.post(
      '$_path/users/$targetAccountId/follow',
      authMode: MebablAuthMode.user,
    );
    return FollowResult.fromJson(_asJsonObject(response.data, 'follow result'));
  }

  Future<void> unfollowUser(String targetAccountId) async {
    _validateId(targetAccountId, 'targetAccountId');
    await core.http.delete(
      '$_path/users/$targetAccountId/follow',
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<SocialConnectionUser>> getFollowers(
    String accountId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(accountId, 'accountId');
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/users/$accountId/followers',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'followers',
    ).map(SocialConnectionUser.fromJson).toList(growable: false);
  }

  Future<List<SocialConnectionUser>> getFollowing(
    String accountId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateId(accountId, 'accountId');
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/users/$accountId/following',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'following',
    ).map(SocialConnectionUser.fromJson).toList(growable: false);
  }

  Future<SocialGraphStats> getSocialGraphStats(String accountId) async {
    _validateId(accountId, 'accountId');
    final response = await core.http.get(
      '$_path/users/$accountId/social-stats',
      authMode: MebablAuthMode.user,
    );
    return SocialGraphStats.fromJson(
      _asJsonObject(response.data, 'social graph statistics'),
    );
  }

  Future<List<FollowRequest>> getMyFollowRequests({
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/me/follow-requests',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'follow requests',
    ).map(FollowRequest.fromJson).toList(growable: false);
  }

  Future<void> acceptFollowRequest(String followId) async {
    _validateId(followId, 'followId');
    await core.http.post(
      '$_path/follow-requests/$followId/accept',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> declineFollowRequest(String followId) async {
    _validateId(followId, 'followId');
    await core.http.post(
      '$_path/follow-requests/$followId/decline',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> muteUser(String targetAccountId) async {
    _validateId(targetAccountId, 'targetAccountId');
    await core.http.post(
      '$_path/users/$targetAccountId/mute',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> unmuteUser(String targetAccountId) async {
    _validateId(targetAccountId, 'targetAccountId');
    await core.http.delete(
      '$_path/users/$targetAccountId/mute',
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<MutedUser>> getMyMutedUsers({
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/me/muted-users',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'muted users',
    ).map(MutedUser.fromJson).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Bookmarks and own privacy settings
  // ---------------------------------------------------------------------------

  Future<Bookmark> bookmarkPost(String postId) async {
    _validateId(postId, 'postId');
    final response = await core.http.post(
      '$_path/posts/$postId/bookmark',
      authMode: MebablAuthMode.user,
    );
    return Bookmark.fromJson(_asJsonObject(response.data, 'bookmark'));
  }

  Future<void> removeBookmarkPost(String postId) async {
    _validateId(postId, 'postId');
    await core.http.delete(
      '$_path/posts/$postId/bookmark',
      authMode: MebablAuthMode.user,
    );
  }

  /// Returns the bookmarked posts, not the bookmark records. The backend
  /// rechecks current post visibility before returning each item.
  Future<List<SocialPost>> getMyBookmarks({
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/me/bookmarks',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'bookmarked posts',
    ).map(SocialPost.fromJson).toList(growable: false);
  }

  Future<UserPrivacy> getMyPrivacy() async {
    final response = await core.http.get(
      '$_path/me/privacy',
      authMode: MebablAuthMode.user,
    );
    return UserPrivacy.fromJson(_asJsonObject(response.data, 'user privacy'));
  }

  /// Updates account privacy and any supplied comment/mention/follower-list
  /// audience values. Null optional values are omitted, not sent as null.
  Future<UserPrivacy> updateMyPrivacy({
    required bool isPrivateAccount,
    String? allowCommentsFrom,
    String? allowMentionsFrom,
    bool? showFollowersList,
    bool? showFollowingList,
  }) async {
    _validateAudience(allowCommentsFrom, 'allowCommentsFrom');
    _validateAudience(allowMentionsFrom, 'allowMentionsFrom');
    final response = await core.http.put(
      '$_path/me/privacy',
      data: {
        'isPrivateAccount': isPrivateAccount,
        'allowCommentsFrom': ?allowCommentsFrom,
        'allowMentionsFrom': ?allowMentionsFrom,
        'showFollowersList': ?showFollowersList,
        'showFollowingList': ?showFollowingList,
      },
      authMode: MebablAuthMode.user,
    );
    return UserPrivacy.fromJson(_asJsonObject(response.data, 'user privacy'));
  }

  // ---------------------------------------------------------------------------
  // Mentions inbox
  // ---------------------------------------------------------------------------

  Future<List<SocialMention>> getMyMentions({
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page: page, pageSize: pageSize);
    final response = await core.http.get(
      '$_path/me/mentions',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asJsonObjectList(
      response.data,
      'mentions',
    ).map(SocialMention.fromJson).toList(growable: false);
  }

  Future<void> markMentionRead(String mentionId) async {
    _validateId(mentionId, 'mentionId');
    await core.http.post(
      '$_path/me/mentions/$mentionId/read',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> markAllMentionsRead() async {
    await core.http.post(
      '$_path/me/mentions/read-all',
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Hashtags
  // ---------------------------------------------------------------------------

  /// Searches hashtag names. Public Application or User JWT is accepted.
  Future<List<SocialHashtag>> searchHashtags(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateHashtagPagination(page: page, pageSize: pageSize);
    final normalized = _normalizeHashtagQuery(query);
    final response = await core.http.get(
      '$_path/hashtags/search',
      queryParameters: {'q': normalized, 'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'hashtags',
    ).map(SocialHashtag.fromJson).toList(growable: false);
  }

  Future<List<SocialHashtag>> getTrendingHashtags({
    int days = 7,
    int take = 20,
  }) async {
    if (days < 1 || days > 30 || take < 1 || take > 50) {
      throw ArgumentError('days must be 1-30 and take must be 1-50.');
    }
    final response = await core.http.get(
      '$_path/hashtags/trending',
      queryParameters: {'days': days, 'take': take},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'trending hashtags',
    ).map(SocialHashtag.fromJson).toList(growable: false);
  }

  Future<List<SocialPost>> getHashtagPosts(
    String tag, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _validateHashtagPagination(page: page, pageSize: pageSize);
    final normalizedTag = _normalizeHashtagQuery(tag);
    final encodedTag = Uri.encodeComponent(normalizedTag);
    final response = await core.http.get(
      '$_path/hashtags/$encodedTag/posts',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
    );
    return _asJsonObjectList(
      response.data,
      'hashtag posts',
    ).map(SocialPost.fromJson).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Polls
  // ---------------------------------------------------------------------------

  Future<SocialPoll> createPoll(
    String postId, {
    required String question,
    required List<String> options,
    bool allowsMultipleChoices = false,
    bool allowVoteChanges = false,
    bool hideResultsUntilVoted = false,
    DateTime? closesAtUtc,
  }) async {
    _validateId(postId, 'postId');
    final normalizedQuestion = _validatePollText(
      question,
      maximumPollQuestionLength,
      'question',
    );
    if (options.length < 2 || options.length > maximumPollOptions) {
      throw ArgumentError.value(
        options,
        'options',
        'A poll must contain between 2 and $maximumPollOptions options.',
      );
    }
    final normalizedOptions = options
        .map(
          (option) =>
              _validatePollText(option, maximumPollOptionLength, 'options'),
        )
        .toList(growable: false);
    final uniqueOptions = normalizedOptions
        .map((value) => value.toLowerCase())
        .toSet();
    if (uniqueOptions.length != normalizedOptions.length) {
      throw ArgumentError.value(
        options,
        'options',
        'Poll options must be unique.',
      );
    }

    final closeUtc = closesAtUtc?.toUtc();
    if (closeUtc != null) {
      final now = DateTime.now().toUtc();
      if (!closeUtc.isAfter(now) ||
          closeUtc.isAfter(now.add(const Duration(days: 365)))) {
        throw ArgumentError.value(
          closesAtUtc,
          'closesAtUtc',
          'Poll closing time must be in the future and within 365 days.',
        );
      }
    }

    final response = await core.http.post(
      '$_path/posts/$postId/poll',
      data: {
        'question': normalizedQuestion,
        'options': normalizedOptions,
        'allowsMultipleChoices': allowsMultipleChoices,
        'allowVoteChanges': allowVoteChanges,
        'hideResultsUntilVoted': hideResultsUntilVoted,
        if (closeUtc != null) 'closesAtUtc': closeUtc.toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return SocialPoll.fromJson(_asJsonObject(response.data, 'poll'));
  }

  /// Retrieves a poll for a readable post. The backend returns 404 if absent.
  Future<SocialPoll> getPostPoll(String postId) async {
    _validateId(postId, 'postId');
    final response = await core.http.get(
      '$_path/posts/$postId/poll',
      authMode: _publicReadAuthMode,
    );
    return SocialPoll.fromJson(_asJsonObject(response.data, 'poll'));
  }

  Future<SocialPoll> castPollVote(
    String pollId, {
    required List<String> optionIds,
  }) async {
    _validateId(pollId, 'pollId');
    if (optionIds.isEmpty || optionIds.length > maximumPollOptions) {
      throw ArgumentError.value(
        optionIds,
        'optionIds',
        'Select between 1 and $maximumPollOptions options.',
      );
    }
    final normalizedIds = optionIds
        .map((id) => id.trim())
        .toList(growable: false);
    for (final id in normalizedIds) {
      _validateId(id, 'optionIds');
    }
    if (normalizedIds.toSet().length != normalizedIds.length) {
      throw ArgumentError.value(
        optionIds,
        'optionIds',
        'Option IDs must be unique.',
      );
    }
    final response = await core.http.post(
      '$_path/polls/$pollId/vote',
      data: {'optionIds': normalizedIds},
      authMode: MebablAuthMode.user,
    );
    return SocialPoll.fromJson(
      _asJsonObject(response.data, 'poll vote result'),
    );
  }

  Future<void> closePoll(String pollId) async {
    _validateId(pollId, 'pollId');
    await core.http.post(
      '$_path/polls/$pollId/close',
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Validation and JSON decoding
  // ---------------------------------------------------------------------------

  static String _validateReactionType(String type) {
    final normalized = type.trim();
    if (normalized.isEmpty ||
        normalized.length > maximumReactionTypeLength ||
        normalized.runes.any(_isControlRune)) {
      throw ArgumentError.value(type, 'type', 'Invalid reaction type.');
    }
    return normalized;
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

  static String _validatePollText(String value, int maxLength, String name) {
    final normalized = value.trim();
    if (normalized.isEmpty ||
        normalized.length > maxLength ||
        normalized.runes.any(_isControlRune)) {
      throw ArgumentError.value(
        value,
        name,
        '$name must contain 1 to $maxLength printable characters.',
      );
    }
    return normalized;
  }

  static String _normalizeHashtagQuery(String value) {
    var normalized = value.trim();
    normalized = normalized.replaceFirst(RegExp(r'^#+'), '');
    if (normalized.isEmpty ||
        normalized.length > 64 ||
        normalized.runes.any(_isControlRune)) {
      throw ArgumentError.value(
        value,
        'tag',
        'Hashtag query must contain 1 to 64 characters.',
      );
    }
    return normalized;
  }

  static void _validateAudience(String? value, String parameterName) {
    if (value == null) return;
    if (!SocialAudience.values.contains(value)) {
      throw ArgumentError.value(
        value,
        parameterName,
        'Audience must be Everyone, Followers or Nobody.',
      );
    }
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

  static void _validatePagination({required int page, required int pageSize}) {
    if (page < 1 || pageSize < 1 || pageSize > maximumPageSize) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and $maximumPageSize.',
      );
    }
  }

  static void _validateHashtagPagination({
    required int page,
    required int pageSize,
  }) {
    if (page < 1 || pageSize < 1 || pageSize > maximumHashtagPageSize) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and $maximumHashtagPageSize.',
      );
    }
  }

  static bool _isControlRune(int rune) =>
      rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f);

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
