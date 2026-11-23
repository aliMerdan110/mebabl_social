# Changelog
## 1.2.1
## 1.2.0

- Explicitly sends the Application User JWT for every Social API request.
- Added paginated reaction retrieval using the backend's `page` and `pageSize` contract.
- Added nested comment creation through `parentCommentId` and `replyToComment`.
- Added `removeRepost` using the backend DELETE route.
- Corrected comment updates to use HTTP PATCH, matching `SdkSocialController` and `MebablCore`.
- Added `isDeleted` to the comment model.
- Added `SocialCommentTree` to project flat, paginated comments into a recursive local tree.
- Updated documentation to distinguish implemented backend APIs from features that require additional backend endpoints.


## 1.1.0

- Aligned service calls and models with the current `SdkSocialController` contract.
- Added `parentCommentId` to the comment response model.
- Added JSON serialization for all social response models.
- Added canonical reaction type constants; `Like` matches the backend likes aggregate.
- Added request validation for comment length, reaction type, pagination, IDs, and post-stat batches.
- Limited post statistics batches to the backend's 100-ID maximum.
- Replaced the unavailable HTTP PATCH client call with PUT and documented the backward-compatible controller route change.
- Clarified that share records an event and does not send a Chat message or invoke the native share sheet.
- Clarified that nested reply creation and remove-repost are not currently exposed by the backend.

## 1.0.2

- Initial release of `mebabl_social`.
- Added integration with `mebabl_core`.
- Added typed social models and service APIs.
