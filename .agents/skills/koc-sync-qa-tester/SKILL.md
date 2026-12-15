---
name: koc-sync-qa-tester
description: Visual QA and Testing guide for KOC-Sync (SEP490). Covers the test pyramid, critical state-machine negative test cases, VietQR idempotency checks, and mapping test evidence into Report 5 and Report 6. Use when writing tests, verifying a feature, or preparing test reports.
---

# KOC-Sync — QA & Tester Visual Playbook

Use this skill when designing test cases, running integration/E2E checks, or preparing **Report 5 (Test Plan)** and **Report 6 (Test Report)**.

## 1. KOC-Sync Testing Pyramid

```mermaid
flowchart TB
    E2E["E2E & Defense Demo Smoke<br/>Web (Playwright) + Mobile (Flutter Integration)<br/>Happy Path: Brief -> Upload -> Pin -> Approve -> VietQR"]
    INT["API & DB Integration Tests<br/>Zod Validation (400), RBAC (403), State Machine (409)<br/>ACID Payout + Webhook Idempotency"]
    UNIT["Unit & Widget Tests<br/>Commission Math, CSV Parser, Safe-Zone Widget<br/>SyncBot Read-Only Guardrail"]

    UNIT --> INT --> E2E
```

## 2. Critical Negative Test Matrix (High-Value for SEP490)

```mermaid
flowchart LR
    T1["Upload before E-Sign"] -->|Expected| R1["400 INVALID_STATE_TRANSITION"]
    T2["Approve with open pins"] -->|Expected| R2["400 Unresolved comments > 0"]
    T3["Duplicate VietQR Webhook"] -->|Expected| R3["200 Idempotent (No 2nd Payout)"]
    T4["KOC calls Admin/Brand route"] -->|Expected| R4["403 FORBIDDEN_ROLE + AuditLog"]
    T5["Bad Affiliate CSV header"] -->|Expected| R5["400 MSG-04 ERR_INVALID_CSV"]
    T6["Ask SyncBot to pay/approve"] -->|Expected| R6["Refused (Read-Only Guardrail)"]
```

## 3. Tester Execution & Report Evidence Checklist
- **Traceability:** Every test case ID (`TC-01..`) must map to a Use Case (`UC-01..UC-25`) and Business Rule (`BR-01..BR-06`) in Report 3.
- **No Fake Logs:** Record real command outputs (`jest` / `vitest`, `flutter test`, `playwright`) and HTTP status codes for Report 5 & 6.
- **Boundary Checks:** Test video file size limits, negative VND amounts, expired JWT tokens, and Ad Rights `+30d` boundary dates.
