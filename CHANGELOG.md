# Changelog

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
