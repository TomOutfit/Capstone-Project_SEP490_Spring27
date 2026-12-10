---
description: Project-wide architecture, API, database, VietQR, and documentation rules for KOC-Sync (SEP490).
---

# KOC-Sync Engineering Rules

## 1. Source of Truth & Spec Alignment
- Always align database schemas, API contracts, and UI flows with:
  - `docs/erd.md` (ERD & State Machines)
  - `docs/api-spec.md` (REST API Contract & RBAC)
  - `docs/ui-ux-spec.md` (Web Control Tower & KOC Mobile App)
- Any change to Prisma schema (`apps/api/prisma/`), API endpoints, or core state machines must keep `docs/` and the SEP490 LaTeX reports in sync.

## 2. Monorepo Structure
- `apps/api`: NestJS Modular Monolith + Prisma (PostgreSQL) + Redis. Enforce DTO validation (`class-validator`), RBAC guards, and transactional boundaries for multi-table writes.
- `apps/web`: Next.js App Router (Web Control Tower). Prefer Server Components for data fetching and keep client boundaries minimal.
- `apps/mobile`: Flutter 3.x (KOC Mobile App). Follow feature-first clean architecture and declarative routing.
- `infra/docker-compose.yml`: Local PostgreSQL, Redis, and MinIO (S3).

## 3. Domain-Critical Invariants
- **Video Versioning & Timestamp Feedback**: Video drafts (`v1`, `v2`, ...) are immutable once submitted; revisions create a new version record linked to timestamped comments.
- **Ad Usage Rights**: Track expiration dates and renewal/revocation states strictly via server-side state transitions.
- **VietQR Payouts**: All payout creation and webhook reconciliation endpoints must be idempotent (use an idempotency key / unique transaction reference) and wrapped in database transactions with audit logging.
- **AI Copilot (`KOC-Bot`)**: Treat LLM outputs as untrusted suggestions; never let AI bypass RBAC checks or mutate financial/payout records without explicit user confirmation.

## 4. Security & Secrets
- Never commit `.env` files, API keys, database credentials, or VietQR merchant secrets. Only `.env.example` belongs in Git.
