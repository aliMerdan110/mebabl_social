# Changelog

## 1.3.0

- Added typed follow/unfollow, followers/following, follow-request and social graph statistics APIs.
- Added mute/unmute and muted-user listing.
- Added private post bookmarks and the owner's bookmarked-post list.
- Added comment reactions and reaction count/current-user fields on Comment.
- Added account privacy and interaction-audience settings APIs.
- Added the current user's mention inbox and mark-read operations.
- Added hashtag search, trending hashtags and hashtag post discovery.
- Added poll creation, retrieval, voting and closing with typed poll/option models.
- Added chronological social feed retrieval with typed SocialPost and attachment models.
- Added opt-in Application Public JWT for read endpoints accepting ApplicationPublicOrUser; mutations and user-private routes remain User JWT-only.
- Kept the existing post reaction, comment, share, repost and post-stat APIs compatible.

## 1.2.1

- Maintenance release.

## 1.2.0

- Explicitly sends the Application User JWT for every Social API request.
- Added paginated reaction retrieval using the backend's `page` and `pageSize` contract.
- Added nested comment creation through `parentCommentId` and `replyToComment`.
- Added `removeRepost` using the backend DELETE route.
- Corrected comment updates to use HTTP PATCH, matching `SdkSocialController` and `MebablCore`.
- Added `isDeleted` to the comment model.
- Added `SocialCommentTree` to project flat, paginated comments into a recursive local tree.

## 1.1.0

- Aligned service calls and models with the `SdkSocialController` contract.
- Added `parentCommentId` to the comment response model.
- Added JSON serialization for social response models.
- Added canonical reaction type constants and request validation.

## 1.0.2

- Initial release of `mebabl_social`.
- Added integration with `mebabl_core`.
