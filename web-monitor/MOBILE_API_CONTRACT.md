# REPUBLIK ROLEPLAY Mobile API Contract

This document describes the backend contract required to connect the PWA to live player, community, and moderation data. It is a design contract, not a claim that these endpoints already exist.

## Current endpoints

- `GET /api/health`: monitoring service health.
- `GET /api/server`: public SA-MP query summary (online state, player count, max players, hostname, gamemode, language, and query timestamp).
- `POST /api/ai`: existing admin-token protected technical assistant. This is not a player login endpoint.

The mobile app currently consumes only `GET /api/server`. Character/account data is intentionally not exposed.

## Required authentication design

Use a dedicated application identity layer. Do not expose the SA-MP SQLite database, password hashes, RCON credentials, OpenAI key, GitHub token, or dashboard token to the browser.

Recommended endpoints:

- `POST /api/mobile/auth/login`: validate credentials server-side, return a short-lived opaque session token and minimal account summary.
- `POST /api/mobile/auth/refresh`: rotate a refresh token; revoke the previous token.
- `POST /api/mobile/auth/logout`: revoke the active session.
- `GET /api/mobile/me`: return the authenticated account and linked character summaries.
- `GET /api/mobile/characters/:id/stats`: return only approved character statistics belonging to the session owner.
- `GET /api/mobile/news` and `GET /api/mobile/events`: public community content.
- `POST /api/mobile/reports`: create a rate-limited support/report ticket for an authenticated player.
- `GET /api/mobile/admin/reports` and moderation actions: require a server-verified admin role and audit every change.

## Security requirements before enabling login

1. Serve the app and API over HTTPS only.
2. Use a dedicated application secret, never reuse `DASHBOARD_TOKEN` or RCON password.
3. Store sessions server-side or use short-lived signed tokens with rotation and revocation.
4. Apply login throttling by account and network source; avoid permanent lockouts based only on shared mobile carrier IPs.
5. Use generic login errors, strict request size limits, input validation, and audit events without logging passwords or tokens.
6. Bind every character query to the authenticated account on the server. Never trust a character ID supplied by the client alone.
7. Enforce roles on the server for every admin endpoint. Hiding an admin button in the UI is not authorization.
8. Use parameterized SQL statements and explicit transactions for any account/database integration.
9. Keep secrets in deployment environment variables. Never commit `.env` or put secrets in PWA assets.
10. Back up the existing game database before introducing any schema migration.

## Suggested response shapes

`GET /api/mobile/me`:
```json
{
  "account": { "displayName": "Nama Akun" },
  "characters": [
    { "id": "opaque-id", "name": "Nama Karakter", "level": 1 }
  ],
  "roles": ["player"]
}
```

`GET /api/mobile/characters/:id/stats`:
```json
{
  "character": {
    "name": "Nama Karakter",
    "level": 1,
    "cash": 0,
    "bank": 0,
    "job": "Belum bekerja",
    "faction": "Warga",
    "playtimeMinutes": 0
  }
}
```

These examples are illustrative. The exact fields must be mapped to the actual gamemode schema and reviewed before implementation.

## Release checklist

- PWA manifest and icon load successfully.
- Service worker caches only the static app shell; API responses are never cached.
- App status panel handles offline, timeout, and malformed responses.
- Automated tests and Node.js syntax checks pass.
- HTTPS deployment and mobile browser install flow are tested.
- Authentication, role checks, rate limits, and audit logging pass security review before player data is enabled.
