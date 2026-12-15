# Social SDK 3.0.0 — Backend compatibility

This release targets the current Babilo Project Account identity model after
Phase 57.8 (`ProjectAccountSocialContentOwnership`) was applied, and the
cursor-paginated Social feed contract.

## Identity and ownership

- Posts and comments are owned by `ProjectId + OwnerAccountId`.
- Post reactions and comment reactions identify the actor by `AccountId`.
- Project social graph relationships use Account identifiers, including
  follower/followed and muter/muted Account relationships.
- SDK response models expose canonical Account properties. During the backend
  rollout, model parsers also accept the former `ownerId` / `userId` property
  names where a canonical Account property is defined; serialization emits only
  canonical names.
- The user-discovery projection is kept separate because its current response
  contract still uses `userId` for the selected Chat recipient. No unverified
  property rename is assumed for that endpoint.

## Content and media

- Content: `/api/sdk/content/posts`; create requests submit `mediaAssetIds` only.
- Social: `/api/sdk/social`; interaction routes are described in `README.md`.
- Feed: `GET /api/sdk/social/feed?cursor={cursor}&pageSize=20` returns
  `{ items, nextCursor, hasMore }`. The cursor is opaque and must be passed back
  unchanged. Feed reads require the Application User JWT.
- Project Media: `/api/sdk/media`; upload and delivery are delegated to
  `mebabl_storage ^2.2.0` and referenced by `MediaAssetId`, never by paths,
  object keys, legacy file IDs, or persisted content URLs.

## Authentication

Mutations and user-owned reads use the Application User JWT. Only controller
actions explicitly marked `ApplicationPublicOrUser` may use the optional public
Application token for reads. Media delivery links are short-lived bearer
capabilities and must not be persisted or logged.

## Historical records and backend limits

Historical attachments with a null `MediaAssetId` are metadata-only; there is no
legacy storage fallback. The current Content API does not expose per-attachment
detach, replacement, or reordering. Post deletion is soft deletion; a reusable
MediaAsset is deleted separately through Project Media after reference checks.
