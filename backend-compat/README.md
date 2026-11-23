# Backend compatibility

`mebabl_social` 1.2.0 matches the inspected `SdkSocialController` contract in
this SDK source snapshot:

- Comment updates use HTTP PATCH. `MebablCore` 1.2.0 exposes
  `MebablHttpClient.patch`, so no controller compatibility patch is required.
- Comment creation sends the optional `parentCommentId` field already accepted
  by `CreateCommentRequest`.
- Reaction and comment listing pass the controller's `page` and `pageSize`
  query parameters.
- Repost removal uses the existing DELETE route.

No backend compatibility modification is required for these operations. The
package does not fabricate follow, mention, bookmark, post-feed, or comment
reaction routes because they are not exposed by the inspected Social API.
