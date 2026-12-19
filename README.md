# mebabl_social

Typed Flutter/Dart client for the Babilo/Mebabl Platform Social API. The SDK
reuses the application's initialized `MebablCore` instance for API base URL,
public Application JWT, authenticated User JWT, token storage and HTTP transport.

## Project Account profiles

`MebablSocialService` exposes a `profiles` client for the backend's
`/api/sdk/profiles` routes. It reads the signed-in profile, reads other
Project Account profiles, updates profile details, and manages avatar/cover
references.

```dart
final social = MebablSocialService(core: core);
final myProfile = await social.profiles.getMyProfile();

final updated = await social.profiles.updateMyProfile(
  username: 'sam',
  displayName: 'Sam',
  bio: 'Hello from Babilo',
);

// Uploads with Unlisted visibility, waits for Media status Ready, then links
// the MediaAsset to the signed-in Account through /me/avatar.
final withAvatar = await social.profiles.uploadAndSetAvatar(
  filePath: imagePath,
);

final withCover = await social.profiles.uploadAndSetCover(
  filePath: coverPath,
);

await social.profiles.removeAvatar();
await social.profiles.removeCover();

// Dispose the parent service when no longer needed. The Profiles client shares
// its Media service with MebablSocialService.
social.dispose();
```

Profile image linking is performed only after the uploaded MediaAsset is an
image, has `Unlisted` visibility, and reaches `Ready`. The backend remains the
authoritative check for same-Project Account ownership, moderation, and Media
Rules. The SDK does not delete the previous MediaAsset when an avatar or cover
is replaced because an asset may be referenced by another resource.


## Requirements

- Dart SDK `>=3.9.2 <4.0.0`
- Flutter
- `mebabl_core: ^1.6.2`
- `mebabl_storage: ^2.3.1`
- Register the signed-in `mebabl_auth` provider with `MebablCore` before using
  methods that require an Application User JWT.

## Installation

```yaml
dependencies:
  mebabl_core: ^1.6.2
  mebabl_storage: ^2.3.1
  mebabl_social: ^3.1.0
```

For a local workspace, use a path dependency:

```yaml
dependencies:
  mebabl_social:
    path: ../mebabl_social
```

Then run `flutter pub get`.

## Initialization and authentication

```dart
final core = await MebablCore.initialize();
final auth = MebablAuthService(core: core);
core.addAuthProvider(auth);

// Default: use the User JWT for reads and writes.
final storage = MebablStorageService(core: core);
final social = MebablSocialService(core: core, mediaService: storage);

// Optional: use the limited public Application JWT for endpoints whose
// backend policy is ApplicationPublicOrUser. Mutations and private endpoints
// continue to use the User JWT regardless of this setting.
final publicSocial = MebablSocialService(
  core: core,
  mediaService: storage,
  usePublicApplicationTokenForPublicReads: true,
);
```

The public-read option applies only to endpoints whose controller policy is
`ApplicationPublicOrUser`: profile reads, post reads, post/comment reactions,
comments, comment reactions, poll retrieval and hashtag discovery. `getPostStats` always uses the
User JWT because its response includes viewer-specific reaction/repost state. These read endpoints
still enforce post visibility, account privacy, block checks, application scope
and rate limits on the backend. The option does not make the feed, followers, bookmarks, own privacy settings
or mention inbox public.

Every write operation uses `MebablAuthMode.user`. A public Application JWT
cannot create, update or delete posts, comments, reactions, shares, reposts,
follows, bookmarks, polls, votes, privacy changes or mention-read updates. The
Core package documents
`MebablAuthMode.application` as the public Application-token policy and
`MebablAuthMode.user` as the Application User JWT policy.

## API coverage

Social base path: `/api/sdk/social`. Content base path: `/api/sdk/content/posts`. Media operations use `mebabl_storage` (`/api/sdk/media`).

### Posts, reactions, comments and feed

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `createPost` | `POST /api/sdk/content/posts` | User |
| `getPost` | `GET /api/sdk/content/posts/{postId}` | Public Application or User |
| `getPosts` | `GET /api/sdk/content/posts` | Public Application or User |
| `updatePost` | `PUT /api/sdk/content/posts/{postId}` | User |
| `deletePost` | `DELETE /api/sdk/content/posts/{postId}` | User |
| `getFeed` | `GET /feed?cursor=&pageSize=` | User |
| `react` | `POST /posts/{postId}/reactions` | User |
| `removeReaction` | `DELETE /posts/{postId}/reactions` | User |
| `getReactions` | `GET /posts/{postId}/reactions` | Public Application or User |
| `createComment`, `replyToComment` | `POST /posts/{postId}/comments` | User |
| `getComments` | `GET /posts/{postId}/comments` | Public Application or User |
| `updateComment` | `PATCH /comments/{commentId}` | User |
| `deleteComment` | `DELETE /comments/{commentId}` | User |
| `getPostStats` | `GET /posts/stats?postIds=...` | User |
| `share` | `POST /posts/{postId}/shares` | User |
| `repost` | `POST /posts/{postId}/reposts` | User |
| `removeRepost` | `DELETE /posts/{postId}/reposts` | User |

```dart
final mediaAsset = await storage.uploadFile(
  filePath: pickedImage.path,
  visibility: MebablMediaVisibility.private,
);
final post = await social.createPost(
  text: 'A post with media',
  mediaAssetIds: [mediaAsset.id],
  visibility: SocialPostVisibility.public,
);
final reaction = await social.react(post.id, type: SocialReactionType.love);
final comments = await social.getComments(post.id, page: 1, pageSize: 30);
final reply = await social.replyToComment(
  post.id,
  parentCommentId: comments.first.id,
  text: 'A reply',
);
final firstPage = await social.getFeed(pageSize: 20);
final secondPage = firstPage.hasMore
    ? await social.getFeed(cursor: firstPage.nextCursor, pageSize: 20)
    : null;
final stats = await social.getPostStats([post.id]);
```

`getFeed` returns a `SocialFeedPage` envelope (`items`, `nextCursor`, `hasMore`)
for cursor-based pagination. `getPost`, `getPosts`, `getMyBookmarks` and
`getHashtagPosts` return `SocialPost` collections/projections, including Project
Media attachment references. The API returns
flat paginated comments; use `SocialCommentTree.fromComments` to project loaded
pages into a local tree.
Post and comment ownership is exposed as `ownerAccountId`; Project social graph
and reaction DTOs expose canonical Account identifiers. Legacy response property
names are accepted during rollout, but serialization uses canonical Account names.
`Comment` also exposes `reactionCount` and `myReaction` when the backend includes
them.

Post reactions use `Like`, `Love`, `Laugh`, `Wow`, `Sad` and `Angry`. `Like` is
the value counted by the current `likes` aggregate.

### Comment reactions

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `reactToComment` | `POST /comments/{commentId}/reactions` | User |
| `removeCommentReaction` | `DELETE /comments/{commentId}/reactions` | User |
| `getCommentReactions` | `GET /comments/{commentId}/reactions` | Public Application or User |

Comment reaction values are `Like`, `Love`, `Haha`, `Wow`, `Sad` and `Angry`.
They are distinct from post reactions (which use `Laugh`, not `Haha`).

### User discovery

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `searchUsers` | `GET /users/search?q=&page=&pageSize=` | User |

`searchUsers` returns a public-safe application-user projection containing
`userId`, `username`, `displayName`, `avatarUrl`, `bio`, `isPrivateAccount`,
`isFollowing` and `hasPendingFollowRequest`. Email, account identifiers and
authentication fields are never returned. Private accounts may be discovered,
but their content remains protected by the backend's follow/privacy policy.
The app uses this result to select recipients before creating a Chat
conversation; Chat authorization still runs on the server.

```dart
final matches = await social.searchUsers('ali', page: 1, pageSize: 30);
```

### Follow graph and mute

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `followUser` | `POST /users/{targetAccountId}/follow` | User |
| `unfollowUser` | `DELETE /users/{targetAccountId}/follow` | User |
| `getFollowers` | `GET /users/{accountId}/followers` | User |
| `getFollowing` | `GET /users/{accountId}/following` | User |
| `getSocialGraphStats` | `GET /users/{accountId}/social-stats` | User |
| `getMyFollowRequests` | `GET /me/follow-requests` | User |
| `acceptFollowRequest` | `POST /follow-requests/{followId}/accept` | User |
| `declineFollowRequest` | `POST /follow-requests/{followId}/decline` | User |
| `muteUser` | `POST /users/{targetAccountId}/mute` | User |
| `unmuteUser` | `DELETE /users/{targetAccountId}/mute` | User |
| `getMyMutedUsers` | `GET /me/muted-users` | User |

Follow graph route identifiers are Project Account IDs (not Application User IDs). Following a public account returns an `Accepted` relation. Following a private
account returns a `Pending` follow request. Accept/decline methods require the
`followId` returned by the incoming follow-request list, not the requester
user ID.

```dart
final result = await social.followUser(targetAccountId);
if (result.isPending) {
  // Wait for the private account owner to approve the request.
}
final followers = await social.getFollowers(targetAccountId);
final graph = await social.getSocialGraphStats(targetAccountId);
```

### Bookmarks and profile privacy

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `bookmarkPost` | `POST /posts/{postId}/bookmark` | User |
| `removeBookmarkPost` | `DELETE /posts/{postId}/bookmark` | User |
| `getMyBookmarks` | `GET /me/bookmarks` | User |
| `getMyPrivacy` | `GET /me/privacy` | User |
| `updateMyPrivacy` | `PUT /me/privacy` | User |

```dart
await social.bookmarkPost(postId);
final savedPosts = await social.getMyBookmarks();

final settings = await social.updateMyPrivacy(
  isPrivateAccount: true,
  allowCommentsFrom: SocialAudience.followers,
  allowMentionsFrom: SocialAudience.followers,
  showFollowersList: false,
  showFollowingList: false,
);
```

`getMyBookmarks` returns readable post projections, not bookmark records. The
backend rechecks current visibility; saving a post does not grant permanent
access if its visibility or follow/block state later changes.

Audience values are `SocialAudience.everyone`, `SocialAudience.followers` and
`SocialAudience.nobody`. `updateMyPrivacy` always sends `isPrivateAccount` and
omits optional settings that are left null.

### Mentions

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `getMyMentions` | `GET /me/mentions` | User |
| `markMentionRead` | `POST /me/mentions/{mentionId}/read` | User |
| `markAllMentionsRead` | `POST /me/mentions/read-all` | User |

```dart
final mentions = await social.getMyMentions(page: 1, pageSize: 30);
await social.markMentionRead(mentions.first.id);
// Or mark the whole inbox as read:
await social.markAllMentionsRead();
```

The inbox DTO includes the actor, content excerpt, post/comment target, read
state and timestamps. The backend returns only mentions the signed-in user can
still access; it does not return another user's inbox.

### Hashtags

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `searchHashtags` | `GET /hashtags/search?q=...` | Public Application or User |
| `getTrendingHashtags` | `GET /hashtags/trending?days=&take=` | Public Application or User |
| `getHashtagPosts` | `GET /hashtags/{tag}/posts` | Public Application or User |

```dart
final matches = await social.searchHashtags('#بابل');
final trending = await social.getTrendingHashtags(days: 7, take: 20);
final posts = await social.getHashtagPosts('بابل', page: 1, pageSize: 20);
```

Search and hashtag-post page sizes are limited to 50. Trending `days` is 1-30
and `take` is 1-50. The service URL-encodes the hashtag path segment. The
backend filters all results through the current application's visibility and
block rules.

### Polls

| SDK method | HTTP method and route | Authentication |
|---|---|---|
| `createPoll` | `POST /posts/{postId}/poll` | User |
| `getPostPoll` | `GET /posts/{postId}/poll` | Public Application or User |
| `castPollVote` | `POST /polls/{pollId}/vote` | User |
| `closePoll` | `POST /polls/{pollId}/close` | User |

```dart
final poll = await social.createPoll(
  postId,
  question: 'Which feature should come next?',
  options: ['Stories', 'Live', 'Groups'],
  allowsMultipleChoices: false,
  allowVoteChanges: true,
  hideResultsUntilVoted: true,
  closesAtUtc: DateTime.now().toUtc().add(const Duration(days: 3)),
);

final votedPoll = await social.castPollVote(
  poll.id,
  optionIds: [poll.options.first.id],
);
```

Poll questions are limited to 280 characters, options to 100 characters, and
a poll must contain 2-10 distinct options. The client validates these limits
for early feedback; the backend remains authoritative. `SocialPoll.totalVotes`,
`SocialPollOption.voteCount` and `percentage` are nullable because the backend
intentionally hides aggregate results until the viewer votes (except for the
post owner). Voter identities are never included in the poll response.

## Pagination and validation

Most Social list endpoints use page-number pagination starting at 1, with a
maximum `pageSize` of 100. The chronological feed is the exception: it uses an
opaque `cursor` and returns `SocialFeedPage` with `items`, `nextCursor`, and
`hasMore`; do not manufacture or decode cursor values. Hashtag search/post
endpoints cap page size at 50.
The service validates GUID route identifiers, page values, comment length,
reaction strings, audience values, hashtag length and poll input before sending
requests. These checks are for early client feedback and are not a security
boundary; server-side authorization and validation remain authoritative.

## Posts and Project Media

Post creation, reading, updating and deletion use the existing Content API. New
post media is uploaded through the unified Project Media SDK and attached by
`mediaAssetIds`. Social SDK does not persist physical storage paths, object keys, or
server-provided content URLs. Media delivery is requested through the Project Media
SDK using the asset ID and a short-lived delivery link.

```dart
final storage = MebablStorageService(core: core);
final social = MebablSocialService(core: core, mediaService: storage);

final media = await storage.uploadFile(
  filePath: pickedImage.path,
  visibility: MebablMediaVisibility.private,
);

// Wait until media.status == MebablMediaProcessingStatus.ready before publishing.
final post = await social.createPost(
  text: 'A post with a photo',
  mediaAssetIds: [media.id],
  visibility: SocialPostVisibility.public,
);

final delivery = await social.createAttachmentDeliveryLink(
  post.attachments.first,
  variantKind: MebablMediaVariantKind.thumbnail,
  // Set true when the post was read with the User JWT (for example, getFeed).
  authenticated: true,
);
final imageUrl = delivery.url;

await social.deletePost(post.id);
// Delete only after all active resource references have been removed.
await storage.deleteMedia(mediaId: media.id);

social.dispose(); // Does not dispose the injected shared Storage service.
publicSocial.dispose();
storage.dispose();
```

`createPost` accepts only Project Media IDs. The backend verifies Project and
Account ownership, moderation state and processing readiness; client-side checks
are not an authorization boundary. Delivery links are short-lived capabilities
and must not be persisted or logged. When public-read mode is enabled, pass
`authenticated: true` for media attached to posts loaded through user-only reads
such as `getFeed`; the default follows the configured public-read mode. The backend currently fixes the attachment
set at post creation; it does not expose an individual attachment detach or
replacement endpoint. Deleting a post makes its attachments inactive, but does
not delete the underlying reusable MediaAssets.

`SocialPostAttachment.mediaAssetId` is nullable only for historical records that
are still returned while backend migration is in progress. The SDK does not expose
legacy file identifiers, legacy paths, or attachment URLs. An attachment without
a `mediaAssetId` cannot be delivered; there is no fallback to an older storage route.

## Features outside these APIs

Mention suggestions, notification transport, chat delivery, story publishing
and a SignalR Social stream belong to their own API/SDK modules. Social discovery
exposes user search. Profile reads and edits are exposed through the
`MebablSocialService.profiles` client backed by the separate Profiles API.

## Error handling

HTTP/authentication failures are propagated by `MebablCore` as
`MebablException`. SDK argument validation throws `ArgumentError`; malformed
or unexpected response payloads throw `FormatException`. Do not treat a local
tap as a successful mutation until the returned `Future` completes. The
service does not perform hidden retries for social writes.
