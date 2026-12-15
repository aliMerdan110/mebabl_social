import 'social_post.dart';

/// Cursor-paginated response returned by GET /api/sdk/social/feed.
class SocialFeedPage {
  final List<SocialPost> items;
  final String? nextCursor;
  final bool hasMore;

  SocialFeedPage({
    required List<SocialPost> items,
    required this.nextCursor,
    required this.hasMore,
  }) : items = List.unmodifiable(items);

  factory SocialFeedPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('Expected feed "items" to be an array.');
    }
    final rawCursor = json['nextCursor'];
    if (rawCursor != null && rawCursor is! String) {
      throw const FormatException(
        'Expected feed "nextCursor" to be a string or null.',
      );
    }
    final rawHasMore = json['hasMore'];
    if (rawHasMore is! bool) {
      throw const FormatException('Expected feed "hasMore" to be a boolean.');
    }
    if (rawHasMore && (rawCursor is! String || rawCursor.trim().isEmpty)) {
      throw const FormatException(
        'A feed page with hasMore=true must include a non-empty nextCursor.',
      );
    }
    return SocialFeedPage(
      items: rawItems
          .map((item) {
            if (item is Map<String, dynamic>) return SocialPost.fromJson(item);
            if (item is Map) {
              return SocialPost.fromJson(item.cast<String, dynamic>());
            }
            throw const FormatException(
              'Expected each feed item to be a JSON object.',
            );
          })
          .toList(growable: false),
      nextCursor: rawCursor as String?,
      hasMore: rawHasMore,
    );
  }
}
