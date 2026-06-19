# Architecture Decision Record: JWT + HttpOnly Refresh Cookie

## Status
Accepted

## Context
Mobile apps need secure authentication. We need to balance security (token theft prevention) with mobile constraints (no browser cookies in native apps, but we use webview for some flows).

## Decision
- **Access token**: Short-lived JWT (15 min) in `Authorization: Bearer` header
- **Refresh token**: Long-lived (30 days) in httpOnly cookie
- **Token rotation**: Refresh tokens are single-use; new refresh token issued on each refresh

## Rationale
1. **Security**: HttpOnly cookies prevent XSS theft of refresh tokens
2. **Mobile-friendly**: Access token in header works in all clients
3. **Rotation**: Limits damage from token theft (max 15 min window)
4. **Revocation**: Refresh token can be revoked server-side (logout all devices)

## Alternatives Considered
- **Both tokens in body**: Simpler but vulnerable to XSS
- **Opaque tokens**: More secure but harder to debug, no client-side decoding
- **Short-lived refresh (24h)**: More secure but worse UX (frequent re-logins)

## Implementation
- Access token: RS256 signed JWT, contains user_id, role, store_id (if applicable)
- Refresh token: Opaque string stored in DB, linked to user, single-use
- Cookie attributes: `HttpOnly`, `Secure`, `SameSite=Lax`, `Path=/api/v1/auth/refresh/`

## Consequences
- **Positive**: Secure, mobile-friendly, revocable
- **Negative**: Slightly more complex client implementation (cookie handling)
