---
name: koc-sync-report-auditor
description: Automated pre-submission auditor for SEP490 Reports 1–7, Diagrams (Context, Use Case, ERD, DB Diagram, Sequence), and CI Test Evidence to eliminate classic FPTU Defense Committee deductions.
---

# KOC-Sync SEP490 Report 1–7 & Defense Auditor Skill (All 5 Members)

Run this checklist before every Review milestone (Review 1, Review 2, Pre-Defense, Final Defense) and before exporting `.docx` / `.xlsx` to `.pdf`.

## 1. Zero-Tolerance Formatting & Template Rules
- [ ] **100% Official FPTU Template preserved:** Never break original headers, borders, auto-numbering formulas (`ROW()-8`, `ROW()-3`), or complexity legends.
- [ ] **No template garbage:** Zero occurrences of `"Hanoi, August 2019"`, `"Cafeteria Ordering System"`, `"PWM"`, `"HuyNMG"`, blue hint text, or `#REF!`.
- [ ] **Labels & Alignment:** Table captions **ABOVE** tables; Figure captions **BELOW** figures; body text **Justified**; Cover Page excluded from page number `1`; Table of Contents refreshed before PDF export.
- [ ] **Consistent Role Naming:** `Supervisor` (or `Mentor`) consistently in English docs; exact 4 RBAC roles (`ADMIN`, `BRAND_MANAGER`, `CAMPAIGN_STAFF`, `KOC`).

## 2. Report-Specific Defense Traps
- **Report 1:** ≥ 3 surveyed existing systems including ≥ 1 local Vietnamese platform (`REVU Vietnam / AccessTrade KOC`); cited 2024–2025 statistics with year & source; clear `LI-1` (CSV) and `LI-2` (VietQR Sandbox).
- **Report 2:** Explicit `210 man-days` part-time justification (5 part-time students × ~3.0 effective man-days/week × 14 active weeks excluding 17-day Tet break); `GitHub Flow + Protect main`; exact `NestJS 10` & `Supabase / Docker + Prisma`.
- **Report 3 (SRS):** Business language ONLY (zero DB table/column names or REST URLs); Context Diagram uses **nouns only** on arrows; Use Case Diagram **FORBIDS verb `Manage`** and separates `Authentication`; Business Rules (`BR-xx`) & Messages (`MSG-xx`) complete.
- **Report 4 (SDD):** Physical **Database Diagram** (PK, FK, types, RLS) matches `apps/api/prisma/schema.prisma` 100%; UML Sequence Diagrams show **`Authentication` before `Authorization`**.
- **Report 5 (Test):** Real automated test data classified into **N (Normal), B (Boundary), A (Abnormal)**; multi-round test log (**Round 1 → Round 2 → Round 3**) showing fixed `Failed → Passed` defects; verifiable **GitHub Actions Run URL + Commit SHA** evidence attached.
