# Changelog

## 1.4.0

- Add authenticated user discovery matching `GET /api/sdk/social/users/search`.
- Add a public-safe search result model for starting conversations and social discovery.

## 1.3.2

- Request post statistics with the authenticated application-user token so `liked` and `reposted` reflect the current viewer.
- Keep all post visibility and aggregation checks authoritative on the backend.
