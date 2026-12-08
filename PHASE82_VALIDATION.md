# Phase 8.2 — Social SDK validation

Validated against the supplied Babilo Platform backend source snapshot and `mebabl_storage` 2.0.2.

- All 47 HTTP method/path combinations exposed by `MebablSocialService` match the `SdkSocialController` and `SdkContentController` routes.
- The Storage dependency exposes the `createDeliveryLink` and `dispose` APIs used by Social SDK.
- New post attachments are created only with `mediaAssetIds` and delivered only through short-lived Project Media delivery links.
- No `/api/sdk/storage` route or old individual-package repository URL remains in the package.
- Server-provided attachment content URLs are ignored and are not serialized by Social models.
- Historical attachments without `mediaAssetId` remain metadata-only; the SDK has no fallback delivery route.

Flutter analysis and tests were not executed in the build environment because Flutter/Dart are not installed. Run `flutter pub get`, `flutter analyze`, and `flutter test` in the SDK workspace before consuming this release.

Backend contract limitation: the current Content API does not expose per-attachment removal, replacement, or reordering. Post deletion is soft deletion; the MediaAsset is deleted separately through Storage after backend reference checks allow it.
