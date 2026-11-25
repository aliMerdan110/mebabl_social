# Optional author metadata in SocialPost

The `SocialPost` model accepts and serializes the following optional projection fields:

- `authorUsername`
- `authorDisplayName`
- `authorPhotoUrl`

They are backward-compatible: existing API responses that omit these properties continue to parse. The Social API feed DTO must return the fields for the client to display full author details for accounts not found through the current user's following list.

A model test was extended to cover parsing and serialization.
