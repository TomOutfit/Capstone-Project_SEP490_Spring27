---
name: koc-sync-flutter-guide
description: KOC-Sync Flutter 3.x Mobile App architecture, 5-tab navigation flow, presigned video upload sequence, E-Sign guardrails, and SyncBot SSE integration. Use when building, reviewing, or debugging features in apps/mobile.
---

# KOC-Sync — Flutter Mobile Visual Guide

Use this skill for all work inside `apps/mobile` so the Flutter app stays 100% aligned with `docs/ui-ux-spec.md`, `docs/api-spec.md`, and Report 3 (`UC-01..UC-25`).

## 1. 5-Tab Creator Navigation Flow

```mermaid
flowchart TB
    APP["KOC-Sync Mobile App (Flutter 3.x)"] --> AUTH{"JWT + Role = KOC?"}
    AUTH -->|No| LOGIN["Login / Register Screen"]
    AUTH -->|Yes| SHELL["5-Tab Bottom Navigation Shell"]

    SHELL --> T1["Tab 1: Briefs<br/>Accept & Digital E-Sign"]
    SHELL --> T2["Tab 2: Upload<br/>Presigned URL Video v1/v2"]
    SHELL --> T3["Tab 3: Revisions<br/>Timestamped Pins & Safe-Zone"]
    SHELL --> T4["Tab 4: Payouts<br/>VietQR Status & Affiliate"]
    SHELL --> T5["Tab 5: SyncBot<br/>Read-Only AI Copilot (SSE)"]
```

## 2. Presigned Video Upload & Revision Sequence

```mermaid
sequenceDiagram
    participant KOC as KOC (Flutter)
    participant API as KOC-Sync API
    participant S3 as MinIO / S3 Storage

    KOC->>API: 1. Check Booking (must be ACCEPTED / DRAFTING)
    API-->>KOC: 2. Return Presigned PUT URL + version (v1/v2)
    KOC->>S3: 3. Direct Multipart Upload (no API bottleneck)
    S3-->>KOC: 4. 200 OK (ETag)
    KOC->>API: 5. Confirm Upload Complete (videoKey, durationSec)
    API-->>KOC: 6. Transition to REVIEW + Notify Brand (FCM)
```

## 3. Flutter Engineering Checklist
- **Routing & State:** Use declarative routing (`go_router`) and feature-first folders (`features/briefs`, `features/upload`, `features/revisions`, `features/payouts`, `features/syncbot`).
- **E-Sign Guard:** Disable `Upload Draft` CTA until `booking.eSignedAt != null` (`BR-05`).
- **Safe-Zone Preview:** Overlay TikTok/Reels UI safe-zone margins when KOC previews `v1/v2` before upload.
- **Error Handling:** Map API envelope `{ success: false, error: { code, message } }` (`MSG-01..MSG-04`) to clean snackbars/banners.
- **Widget & Integration Tests:** Pair every new screen with widget tests (see `flutter-add-widget-test` skill).
