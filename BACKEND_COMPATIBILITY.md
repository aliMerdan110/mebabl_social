# Social SDK 2.0.2 — Backend compatibility

This SDK version is aligned with the supplied Babilo Platform backend snapshot.

## API contracts

- Content: `/api/sdk/content/posts`
  - `POST` creates posts with `mediaAssetIds` only.
  - `GET` reads a post or a page of posts.
  - `PUT` updates text and visibility; attachment lists are immutable through the current API.
  - `DELETE` soft-deletes the post.
- Social: `/api/sdk/social`
  - reactions, comments, comment reactions, shares, reposts, statistics, feed,
    bookmarks, user discovery, follow graph, follow requests, muting, privacy,
    mentions, hashtags, and polls use the controller routes listed in `README.md`.
- Project Media: `/api/sdk/media`
  - upload and delivery are delegated to `mebabl_storage` 2.0.2.
  - attachments are submitted and resolved by `MediaAssetId`, never by a path,
    bucket key, legacy file ID, or persisted URL.

## Authentication

- Mutations and user-owned reads use the Application User JWT.
- Only controller actions marked `ApplicationPublicOrUser` use the optional
  public Application token for reads.
- Media delivery links are obtained through the Storage SDK. The URL returned by
  the delivery-link API is a short-lived bearer capability and must not be saved.
  Pass `authenticated: true` when resolving media from user-only reads such as
  the authenticated feed, even if public-read mode is enabled for other calls.

## Historical records

The backend snapshot still projects historical post attachment rows whose
`MediaAssetId` is null. The model can read their metadata, but the Social SDK
exposes no fallback route and cannot deliver them. Those records must be migrated
or removed by the backend cleanup phase; this package does not call the old
storage API.

## Backend limitation

The current Content API does not support per-attachment detach, reorder, or
replacement. `updatePost` changes text and visibility only. `deletePost` marks
the post deleted; deleting a shared MediaAsset remains a separate Storage SDK
operation guarded by backend resource-reference checks.
