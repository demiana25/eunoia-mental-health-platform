# EUNOIA Authentication API

Node.js + TypeScript + Express + Prisma 6 + SQL Server. Clean Architecture starter.

## Setup
1. Install Node.js LTS, SQL Server and enable TCP/IP; confirm SQL Server accepts connections on port 1433.
2. Run `npm install`.
3. Copy `.env.example` to `.env`, set a working SQL Server username/password, a strong JWT secret, and your Google OAuth Web client ID.
4. Create database `Eunoia` in SQL Server (or ensure your SQL account has database creation permissions).
5. Run `npx prisma migrate dev --name init_auth` then `npx prisma generate`.
6. Run `npm run dev`.

For Windows Authentication, Prisma SQL Server supports `integratedSecurity=true` with a suitable native driver configuration; do not assume the example SQL-login URL will work without enabling SQL authentication. Never commit `.env`.

## Endpoints
- POST `/api/auth/register`: `{ "name":"Farah", "email":"farah@example.com", "password":"Secure123", "emergencyPhone":"+201001234567" }`
- POST `/api/auth/login`: `{ "email":"farah@example.com", "password":"Secure123" }`
- POST `/api/auth/google`: `{ "idToken":"GOOGLE_ID_TOKEN" }` (verified server-side)
- PATCH `/api/auth/emergency-phone`: `{ "emergencyPhone":"+201001234567" }`, Authorization: Bearer JWT

Google first-time users get `needsEmergencyPhone=true` and should complete the emergency phone step before entering protected app features. Implement the check in protected feature APIs too; the phone endpoint itself intentionally remains accessible. Existing email/password accounts are not automatically linked to Google for account security.

## ERD
```mermaid
erDiagram
  User {
    int id PK
    string name
    string email UK
    string passwordHash "nullable"
    string emergencyPhone "nullable"
    string googleId UK "nullable"
    datetime createdAt
    datetime updatedAt
  }
```

## Notes
This starter does not include refresh tokens, password reset, email verification, Google-account linking, rate limiting, or production security hardening. Configure HTTPS, CORS allowlists and login rate limits before deployment. Test with Postman and your Flutter app.
