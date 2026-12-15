---
name: koc-sync-onboarding-flow
description: Visual guide for KOC-Sync team members to learn the end-to-end business workflow, runtime architecture (Web, Mobile, API, Infra), and cross-module state transitions using diagrams. Use when onboarding a member, explaining how features connect, or tracing how a request flows through the system.
---

# KOC-Sync — Business & Runtime Flow (Visual Onboarding)

Use this skill whenever a team member asks *"How does KOC-Sync work?"*, *"How do modules connect?"*, or *"What happens when a request runs?"*.

## 1. End-to-End Business Lifecycle

```mermaid
flowchart LR
    A["1. Brand Manager<br/>Create Campaign"] --> B["2. Invite KOC<br/>(Booking: INVITED)"]
    B --> C["3. KOC Mobile<br/>E-Sign Brief (ACCEPTED)"]
    C --> D["4. Upload Video v1<br/>Presigned S3/MinIO (DRAFTING)"]
    D --> E["5. Brand Studio<br/>Pin Timestamped Comments (REVIEW)"]
    E -->|Needs Fix| F["6. KOC Uploads v2+<br/>Resolve Pins"]
    F --> E
    E -->|All Pins Resolved| G["7. Approve Final Video<br/>(APPROVED)"]
    G --> H["8. Activate Ad Usage Rights<br/>(+30d / +60d Countdown)"]
    G --> I["9. VietQR Milestone Payout<br/>& Affiliate CSV (PAID)"]
    H -.->|Expiry Alert| J["SyncBot AI Copilot<br/>(Read-Only Insights)"]
    I -.->|Status Query| J
```

## 2. System Runtime Architecture (Web + Mobile + API + Infra)

```mermaid
flowchart TB
    subgraph Clients["Client Layer"]
        WEB["Web Control Tower<br/>Next.js App Router (Brand / Staff / Admin)"]
        MOB["Creator Mobile App<br/>Flutter 3.x (5 Tabs + E-Sign + SyncBot)"]
    end

    subgraph Core["Backend Core (apps/api)"]
        API["REST /api/v1 + OpenAPI 3.1<br/>RBAC Guard + Zod Validation + SSE"]
        SM["State Machine & ACID Ledger<br/>Campaign / Video / AdRights / Payout"]
        AI["SyncBot Service (Read-Only)<br/>SSE Streaming + DB Grounding"]
    end

    subgraph Data["Data & External Services (infra/)"]
        PG[("PostgreSQL + Prisma<br/>9 Core Entities + AuditLog")]
        RD[("Redis<br/>Cache, Rate Limit, Locks")]
        S3[("MinIO / S3 / R2<br/>Presigned Video Upload")]
        EXT["VietQR / PayOS Webhook<br/>+ FFmpeg + FCM Push"]
    end

    WEB -->|HTTPS / SSE| API
    MOB -->|HTTPS / SSE| API
    WEB -.->|Direct Upload| S3
    MOB -.->|Direct Upload| S3
    API --> SM
    API --> AI
    SM --> PG
    SM --> RD
    SM --> EXT
    AI -->|Read-Only| PG
```

## 3. Core Booking State Machine

```mermaid
stateDiagram-v2
    [*] --> INVITED: Brand invites KOC
    INVITED --> ACCEPTED: KOC E-Signs Brief
    ACCEPTED --> DRAFTING: KOC uploads Video v1
    DRAFTING --> REVIEW: Submitted to Brand Studio
    REVIEW --> DRAFTING: Brand pins timestamp feedback
    REVIEW --> APPROVED: All pins resolved & Brand approves
    APPROVED --> PAID: VietQR webhook settled (ACID)
    PAID --> [*]
```

## 4. Team Module Ownership Map (5 Members)

| Module | Primary Surface | Core Entities | Key Invariant |
| :--- | :--- | :--- | :--- |
| **Auth & RBAC** | Web + Mobile + API | `User`, `AuditLog` | Strict role guard (`ADMIN`, `BRAND`, `STAFF`, `KOC`) |
| **Campaign Funnel** | Web Kanban + Mobile Briefs | `Campaign`, `CampaignBooking` | Must E-Sign before `DRAFTING` |
| **Video Studio** | Web Player + Mobile Upload | `VideoSubmission`, `VideoComment` | Immutable versions (`v1`, `v2`); no `APPROVED` with open pins |
| **Ad Usage Rights** | Web Tracker + Cron/Alerts | `AdUsageRight` | Server-side expiry & `+30d` extension audit |
| **Finance & SyncBot** | Web VietQR/CSV + Mobile Tabs | `Payout`, `AffiliateOrder` | Idempotent VietQR + Read-Only SyncBot |
