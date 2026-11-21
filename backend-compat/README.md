# Backend compatibility for `mebabl_social` 1.1.0

The existing `SdkSocialController.UpdateComment` action currently has:

```csharp
[HttpPatch("comments/{commentId:guid}")]
```

The published Mebabl Core HTTP client used by this SDK exposes `put`, not `patch`. To keep existing PATCH clients working while allowing the SDK's PUT call, add the PUT attribute to the same action:

```csharp
[HttpPut("comments/{commentId:guid}")]
[HttpPatch("comments/{commentId:guid}")]
public async Task<IActionResult> UpdateComment(
    Guid commentId,
    [FromBody] UpdateCommentRequest request,
    CancellationToken cancellationToken)
{
    // Keep the existing method body unchanged.
}
```

Do not add a second method with duplicated update logic. Both HTTP verbs should route to the same existing action and MediatR command.

## Current contract limitations confirmed from the controller

- `CreateCommentRequest` contains only `Text`; nested reply creation via `ParentCommentId` is not implemented by the current API.
- `Share` records a social share event; there is no `conversationId` or recipient in the request and it does not send a Chat message.
- There is a create-repost endpoint, but no remove-repost endpoint.
- `GetReactions` currently has no pagination parameters.
