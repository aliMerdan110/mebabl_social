# mebabl_social 1.3.0 — Babilo Social API alignment

## Added coverage from the current backend controller

- Social feed read.
- Follow/unfollow, followers/following, graph stats and incoming follow requests.
- Accept/decline follow requests using the backend `followId` route contract.
- Mute/unmute and muted-user list.
- Bookmarks and readable bookmarked-post list.
- Comment reactions and comment reaction aggregates.
- Own privacy settings: private account, comment/mention audience and follower-list visibility.
- Mention inbox and read-state operations.
- Hashtag search, trending and hashtag post list.
- Poll create/read/vote/close.

## Authentication behavior

- All mutations and user-owned endpoints use `MebablAuthMode.user`.
- Reads whose backend policy is `ApplicationPublicOrUser` can optionally use
  `MebablAuthMode.application` via `usePublicApplicationTokenForPublicReads`.
- No `UserId`/actor identity is accepted in write payloads; backend identity is
  derived from the User JWT.

## Models

Added strongly typed models for SocialPost/attachments, follow graph, muted
users, bookmarks, comment reactions, privacy settings, mentions, hashtags and
polls. `Comment` now contains `reactionCount` and `myReaction`.

## Backward compatibility

Existing reaction, comment/reply, share, repost and post-stat method signatures
are retained. No new routes were invented for Social block/unblock, post
creation, media upload, chat delivery or notification transport; those remain
in their respective SDK/API modules.

## Validation status

Static package checks confirmed exported/imported files exist and package source
files are present. Dart/Flutter executables were not available in the file
processing environment, so `dart analyze` and `flutter test` must be run on the
developer workstation.
