# KOC-Sync (`KOC-Sync-SEP490`)

**KOL/KOC Campaign Management, Video Versioning, and Ad Usage Rights Platform**  
*FPT University Quy Nhơn — Capstone Project SEP490 (Spring 2027)*  
*Official Repository:* https://github.com/TomOutfit/KOC-Sync-SEP490

---

## Overview

Brands and marketing agencies managing dozens of KOL/KOC creators via chat and spreadsheets often face missed content deadlines, fragmented video revision feedback, unverified Affiliate performance, and legal risks from expired paid-ad usage rights.

**KOC-Sync** unifies the end-to-end creator collaboration lifecycle into a single platform—connecting **Brand/Agency Control Tower (Web)** and **Creator App (Mobile)**—covering campaign booking, digital E-Sign briefs, frame-accurate video versioning, ad-rights expiry governance, and VietQR milestone payouts.

## Key Capabilities

- **Campaign Funnel & E-Sign Briefs:** Track creators across `Invited → Accepted → Drafting → Review → Approved → Paid` with digital brief acceptance and immutable audit trails.
- **Video Versioning & Safe-Zone Studio:** Side-by-side `v1/v2` draft comparison, TikTok/Reels safe-zone overlay, and timestamped revision pins.
- **Ad Usage Rights Governance:** Real-time license countdowns, automated expiry alerts (`7d / 3d / 24h`), and `+30d` usage-rights extensions.
- **Affiliate & VietQR Payouts:** Commission reconciliation, ACID-safe milestone settlement with idempotency protection, and instant VietQR payload generation.
- **SyncBot AI Copilot (Read-Only):** Natural-language assistant for campaign status, deadline reminders, and policy queries with strict human-in-the-loop approval.

## Architecture & Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Web Control Tower** | Next.js (App Router), TypeScript, Tailwind CSS |
| **Creator Mobile App** | Flutter 3.x (5-tab experience: Briefs, Upload, Revisions, Payouts, SyncBot) |
| **Backend & Data** | NestJS (Modular Monolith), Prisma ORM, PostgreSQL (Supabase / Docker), Redis |
| **Shared Contracts** | TypeScript Single Source of Truth (`packages/contracts`) |
| **Media & Integrations** | S3 / MinIO Presigned Storage, FFmpeg, VietQR / PayOS Webhook, FCM |

## Repository Structure

```text
├── apps/
│   ├── api/            # NestJS Modular Monolith + Prisma (PostgreSQL)
│   ├── web/            # Next.js Web Control Tower
│   └── mobile/         # Flutter KOC Mobile App
├── packages/
│   └── contracts/      # Shared TypeScript DTOs, Enums & API Response Envelopes
├── infra/              # Docker Compose (PostgreSQL 16, Redis 7, MinIO + bucket init)
├── docs/               # Architecture, ERD, API Contract & UI/UX Specs
└── .agents/            # Engineering rules & AI Agent verification skills
```

## Quick Start

1. **Configure environment variables:**
   Copy `.env.example` to `.env` (and `apps/api/.env`) and set your `DATABASE_URL` (shared Supabase PostgreSQL or local Docker via `npm run infra:up`).
2. **Generate Prisma client & run Backend API:**
   ```bash
   npm run db:generate
   npm run api:dev
   ```
3. **Verify endpoints:**
   - Health check: `http://localhost:4000/api/v1/health`
   - Scalar API Docs: `http://localhost:4000/docs`
   - Swagger UI: `http://localhost:4000/api/v1/swagger`
4. **Run automated tests:**
   ```bash
   npm run api:build
   npm run api:test
   ```

## Team Members & Module Ownership (SEP490 — Spring 2027)

| Code | Member (Student ID) | Role & Primary Scope |
| :--- | :--- | :--- |
| **TV1 (`AnNB`)** | Nguyen Binh An (`QE190061`) | Leader / Backend Architecture, `packages/contracts`, Prisma Schema, Auth/RBAC, Campaigns & Bookings |
| **TV2 (`NguyenDH`)** | Dong Hoang Nguyen (`QE190079`) | Web Frontend (`apps/web` Next.js Control Tower) |
| **TV3 (`DuyNHN`)** | Nguyen Huu Nhat Duy (`QE190171`) | QA, Database, DevOps/CI, Audit, Ad Rights, Payouts & Affiliate |
| **TV4 (`PhuNV`)** | Nguyen Vinh Phu (`QE180136`) | Video Pipeline, Comments, FFmpeg, Storage & AI (`SyncBot` Read-Only) |
| **TV5 (`TramPNB`)** | Phan Ngoc Bao Tram (`QE190111`) | Mobile (`apps/mobile` Flutter 5-Tab App) & UI/UX Design System |

## Git & Quality Workflow

- `main` is protected by an active GitHub Ruleset (**PR required**, **1+ approval**, **all review threads resolved**, no direct push/force-push).
- Feature branches follow `feat/tv<n>-<scope>` (e.g., `feat/tv1-core-auth`, `feat/tv2-web-core`).
- Never commit `.env` files or secrets; only `.env.example` belongs in Git.

---

*Built for **SEP490 — Spring 2027**, Software Engineering, FPT University Quy Nhơn.*
