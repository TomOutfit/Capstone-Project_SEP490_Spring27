<div align="center">
  <img src="../../docs/assets/logo.jpg" alt="KOC-Sync Logo" width="72" height="72" />
  <h2>@koc-sync/api — Backend API</h2>
  <p>
    <img src="https://img.shields.io/badge/NestJS-E0234E?style=for-the-badge&logo=nestjs&logoColor=white" alt="NestJS" />
    <img src="https://img.shields.io/badge/Prisma-2D3748?style=for-the-badge&logo=prisma&logoColor=white" alt="Prisma" />
    <img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
    <img src="https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=111111" alt="Supabase" />
    <img src="https://img.shields.io/badge/Jest-C21325?style=for-the-badge&logo=jest&logoColor=white" alt="Jest" />
  </p>
</div>

Modular Monolith REST API for **KOC-Sync** (`/api/v1`), backed by Prisma ORM, PostgreSQL, JWT Auth + 4-Role RBAC (`ADMIN`, `BRAND_MANAGER`, `CAMPAIGN_STAFF`, `KOC`), and interactive Scalar API documentation (`/docs`).

## Commands

```bash
npm run prisma:generate   # Generate Prisma Client
npm run prisma:seed       # Seed 4 default role accounts
npm run start:dev         # Start NestJS API on http://localhost:4000/api/v1
npm run build             # Compile TypeScript to dist/
npm test                  # Run Jest unit tests
```
