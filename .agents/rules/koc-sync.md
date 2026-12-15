---
description: Project-wide architecture, API, database, VietQR, and documentation rules for KOC-Sync (SEP490).
---

# KOC-Sync Engineering Rules

## 1. Source of Truth & Spec Alignment
- Always align database schemas, API contracts, and UI flows with:
  - `docs/erd.md` (ERD & State Machines)
  - `docs/api-spec.md` (REST API Contract & RBAC)
  - `docs/ui-ux-spec.md` (Web Control Tower & KOC Mobile App)
- Any change to Prisma schema (`apps/api/prisma/`), API endpoints, or core state machines must keep `docs/` and the SEP490 Reports (`Report 1–7`) in sync.

## 2. Monorepo Structure
- `apps/api`: NestJS Modular Monolith + Prisma (PostgreSQL) + Redis. Enforce DTO validation (`class-validator`), RBAC guards, and transactional boundaries for multi-table writes.
- `apps/web`: Next.js App Router (Web Control Tower). Prefer Server Components for data fetching and keep client boundaries minimal.
- `apps/mobile`: Flutter 3.x (KOC Mobile App, 5 tabs: Briefs, Upload, Revisions, Payouts, SyncBot). Follow feature-first clean architecture and declarative routing.
- `infra/docker-compose.yml`: Local PostgreSQL, Redis, and MinIO (S3).

## 3. Domain-Critical Invariants
- **Video Versioning & Timestamp Feedback**: Video drafts (`v1`, `v2`, ...) are immutable once submitted; revisions create a new version record linked to timestamped comments.
- **Ad Usage Rights**: Track expiration dates and renewal/revocation states strictly via server-side state transitions.
- **VietQR Payouts**: All payout creation and webhook reconciliation endpoints must be idempotent (use an idempotency key / unique transaction reference) and wrapped in database transactions with audit logging.
- **AI Copilot (`SyncBot`)**: Treat LLM outputs as untrusted suggestions (`READ-ONLY`); never let AI bypass RBAC checks or mutate bookings, ad rights, or payout records without explicit user confirmation.

## 4. Team Workflow & Visual Skills
- Onboarding & business/runtime diagrams: `koc-sync-onboarding-flow`
- Flutter 5-tab mobile architecture: `koc-sync-flutter-guide`
- QA test pyramid & negative cases: `koc-sync-qa-tester`
- Pre-merge / pre-report cross-check gate: `koc-sync-cross-check`

## 4. Security & Secrets
- Never commit `.env` files, API keys, database credentials, or VietQR merchant secrets. Only `.env.example` belongs in Git.
