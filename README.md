# KOC-Sync

**KOL/KOC Campaign Management, Video Versioning, and Ad Usage Rights Platform**  
*FPT University Capstone Project — SEP490 (Spring 2027)*

---

## Overview

Brands and marketing agencies managing dozens of KOL/KOC creators via chat and spreadsheets often face missed content deadlines, fragmented video revision feedback, unverified Affiliate performance, and legal risks from expired paid-ad usage rights.

**KOC-Sync** unifies the end-to-end creator collaboration lifecycle into a single platform—connecting **Brand/Agency Control Tower (Web)** and **Creator App (Mobile)**—covering campaign booking, digital E-Sign briefs, frame-accurate video versioning, ad-rights expiry governance, and VietQR milestone payouts.

## Key Capabilities

- **Campaign Funnel & E-Sign Briefs:** Track creators across `Invited → Accepted → Drafting → Review → Approved → Paid` with digital brief acceptance and immutable audit trails.
- **Video Versioning & Safe-Zone Studio:** Side-by-side `v1/v2` draft comparison, TikTok/Reels safe-zone overlay, and timestamped revision pins.
- **Ad Usage Rights Governance:** Real-time license countdowns, automated expiry alerts, and `+30d` usage-rights extensions.
- **Affiliate & VietQR Payouts:** CSV order commission reconciliation, ACID-safe milestone settlement, and instant VietQR payload generation.
- **SyncBot AI Copilot (Read-Only):** Natural-language assistant for campaign status, deadline reminders, and policy queries with strict human-in-the-loop approval.

## Architecture & Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Web Control Tower** | Next.js (App Router), TypeScript, Tailwind CSS |
| **Creator Mobile App** | Flutter 3.x (5-tab experience: Briefs, Upload, Revisions, Payouts, SyncBot) |
| **Backend & Data** | NestJS (Modular Monolith), Prisma ORM, PostgreSQL, Redis |
| **Media & Integrations** | S3 / MinIO Presigned Storage, FFmpeg, VietQR / PayOS Webhook, FCM |

## Repository Structure

```text
├── apps/
│   ├── api/        # NestJS Modular Monolith + Prisma (PostgreSQL)
│   ├── web/        # Next.js Web Control Tower
│   └── mobile/     # Flutter KOC Mobile App
├── infra/          # Docker Compose (PostgreSQL, Redis, MinIO)
└── docs/           # Architecture, ERD, API Contract & UI/UX Specs
```

---

*Built for **SEP490 — Spring 2027**, Software Engineering, FPT University.*
