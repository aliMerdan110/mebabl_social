# Changelog

## 3.1.0

- Added Project Account profile read and update APIs.
- Added avatar and cover linking/removal APIs.
- Added upload-and-set helpers that upload profile images as Unlisted and wait for Media processing to reach Ready before linking them.
- Reuses the existing Project Media service and enforces the backend profile image contract on the client.


## 3.0.2

- Remove unnecessary string escapes in model validation messages.
- Use a null-aware map spread for the optional feed cursor query parameter.


## 3.0.1

- Use the Storage SDK `authMode` API for media delivery links.
- Preserve the deprecated `authenticated` argument as a backward-compatible adapter.
- Keep delivery authorization explicit: public reads use the Public Application token; user-only reads use the User token.


## 3.0.0

- Align Core and Project Media dependencies with `mebabl_core ^1.6.1` and `mebabl_storage ^2.2.0`.
- Require Dart 3.9.2 and Flutter 3.35.0 or newer.
- Align post/comment ownership and social graph/reaction response models with Project Account identifiers.
- Parse legacy identity response property names during backend rollout while serializing canonical Account property names.
- Replace page-number feed retrieval with the backend cursor contract and typed `SocialFeedPage` envelope.
- Remove obsolete backend compatibility patches and generated/local project artifacts.


## 2.0.2

- Require Project Media SDK `mebabl_storage ^2.0.2`.
- Remove the remaining old Storage API URL from Social test fixtures.
- Keep media delivery asset-ID based; server content URLs are ignored and never serialized.
- Allow per-attachment User-token delivery when a post was loaded through a user-only endpoint.
- Align package repository and issue-tracker metadata with the Babilo SDK repository.


## 2.0.1

- Replace six nullable collection-entry guards with Dart null-aware map elements.
- No API behavior changes: null optional fields continue to be omitted from requests.


## 2.0.0

- Integrate Social post CRUD with the existing Content API.
- Attach Project Media assets by `mediaAssetIds` and resolve delivery through the Storage SDK.
- Remove Storage V1 identifiers, direct file paths and persisted attachment URLs from the Social model.
- Remove generated, IDE, VCS and one-off compatibility artifacts from the package.


## 1.4.0

- Add authenticated user discovery matching `GET /api/sdk/social/users/search`.
- Add a public-safe search result model for starting conversations and social discovery.

## 1.3.2

- Request post statistics with the authenticated application-user token so `liked` and `reposted` reflect the current viewer.
- Keep all post visibility and aggregation checks authoritative on the backend.
