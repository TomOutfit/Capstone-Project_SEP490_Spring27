---
name: koc-sync-fintech-adrights
description: ACID-safe VietQR milestone payouts (idempotencyKey, dispute reconciliation), Affiliate CSV import validation, and Ad Usage Rights lifecycle (expiry cron 7d/3d/24h & +30d extension) for KOC-Sync.
---

# KOC-Sync FinTech & Ad Rights Governance Skill (TV1 `AnNB` & TV3 `DuyNHN`)

Use this skill whenever implementing or testing `modules/payouts`, `modules/rights`, `modules/affiliate`, or `modules/audit`.

## 1. VietQR Milestone Payout Invariants (`LI-2`)
- **Cross-Module Release Guard:** A final milestone payout CANNOT transition to `PAID` unless:
  1. `video_submissions.status == 'APPROVED'` (with `0` unresolved `CRITICAL` comments), AND
  2. `ad_usage_rights.status == 'ACTIVE'` (digital consent signed).
- **Idempotency Lock:** Every `generate-vietqr`, `mark-paid`, and simulated webhook reconciliation request MUST carry a unique `idempotencyKey` / `transaction_ref` checked inside a `prisma.$transaction(...)` block. Duplicate retries MUST return the existing settled result instead of double-paying.
- **Discrepancy Handling:** If transferred amount ≠ `payout.amount_vnd`, transition status to `DISPUTED` (never silently mark `PAID`) and write an `AuditLog` record.
- **No Hard Delete:** Financial records and `audit_logs` are strictly append-only / soft-status.

## 2. Ad Usage Rights Lifecycle (`ACTIVE → EXPIRING_SOON → EXPIRED`)
- **Digital Consent:** Capture `consent_signed_at`, `channels[]`, `start_date`, and `expiry_date`.
- **Automated Expiry Cron (BullMQ / Redis):**
  - Run daily scan: notify Brand & KOC at **7 days**, **3 days**, and **24 hours** before `expiry_date` (set `EXPIRING_SOON`, deduplicate via `last_alert_sent_at`).
  - Once `now() > expiry_date`: automatically transition to `EXPIRED` and revoke clean-asset download / Ad Code usage permissions.
- **Extension Flow (`+30d / +60d / +90d`):** Increment `renewal_count`, extend `expiry_date`, generate supplemental payout milestone, and log in `audit_logs`.

## 3. Affiliate CSV Reconciliation (`LI-1`)
- Strictly parse standardized CSV files (no unauthorized private scraping of TikTok Shop / Shopee).
- Validate duplicate `(affiliate_link_id, reported_date)` upserts, require `evidence_url` for KOC-submitted metrics, and enforce `UNVERIFIED → VERIFIED | DISPUTED` review by `BRAND_MANAGER` or `CAMPAIGN_STAFF`.
