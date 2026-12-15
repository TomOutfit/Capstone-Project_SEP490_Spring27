---
name: koc-sync-cross-check
description: Cross-feature invariant and spec-to-code compliance checklist for KOC-Sync. Use before merging a PR, after editing Prisma/API/UI, or before submitting SEP490 Reports to ensure all modules and docs stay 100% synchronized.
---

# KOC-Sync — Cross-Feature & Spec Sync Gate

Run this gate at every **module completion**, **PR merge**, or **Report submission**.

## 1. Cross-Sync Verification Flow

```mermaid
flowchart LR
    C["Code Change<br/>(API / Web / Mobile / Prisma)"] --> S1{"1. Schema & ERD<br/>prisma <-> docs/erd.md?"}
    S1 -->|Mismatch| F1["Update Migration or Docs"]
    S1 -->|Match| S2{"2. API & Clients<br/>openapi.json <-> Web & Flutter?"}
    S2 -->|Mismatch| F2["Regenerate / Align DTOs"]
    S2 -->|Match| S3{"3. Domain Invariants<br/>E-Sign, Pins, VietQR, SyncBot?"}
    S3 -->|Fail| F3["Fix Guard / Transaction"]
    S3 -->|Pass| S4["4. Build & Test Pass<br/>Ready to Merge & Log in Report"]
```

## 2. Mandatory Cross-Feature Invariants
1. **Booking <-> Video:** `VideoSubmission` cannot be created unless `CampaignBooking.status` is `ACCEPTED` or `DRAFTING` (`eSignedAt != null`).
2. **Video <-> Approval:** `CampaignBooking` cannot move to `APPROVED` while any `VideoComment` on the latest version has `resolved = false`.
3. **Approval <-> Ad Rights & Payout:** Approving final video unlocks `AdUsageRight` countdown and `Payout` generation (`ACID` + idempotency key).
4. **SyncBot <-> All Modules:** `SyncBot` is strictly `READ-ONLY` and must never mutate bookings, ad rights, or payouts.
5. **Code <-> Docs:** Verify `25 Core Use Cases` (`UC-01..UC-25`) and `9 Entities` match between `apps/api`, `docs/`, and `Report 3 & 4`.
