---
name: koc-sync-ai-ffmpeg-pipeline
description: FastAPI + FFmpeg video metadata/keyframe extraction, AI Pre-Compliance scoring (strict JSON + manual fallback + eval dataset), and SyncBot Read-Only Grounded Copilot rules for KOC-Sync (SEP490 SE+AI).
---

# KOC-Sync AI & FFmpeg Pipeline Skill (TV4 — `PhuNV`)

Use this skill whenever building or reviewing `apps/ai-worker` (FastAPI + FFmpeg), `apps/api/src/modules/ai`, `apps/api/src/modules/videos`, or AI Compliance UI cards.

## 1. FFmpeg Fast Pre-Processing (Avoid Timeout Risk)
- **Never send full raw MP4 files directly to an LLM.**
- Extract in `< 3 seconds` via FFmpeg:
  1. Technical metadata (`ffprobe`): resolution, aspect ratio (`9:16` / `16:9`), duration (sec), FPS, codec, file size.
  2. `3–5` representative keyframes (evenly spaced across duration).
  3. Audio track → speech-to-text transcript (or caption/script fallback when audio is absent).

## 2. Strict AI Pre-Compliance Contract (`Input → Output JSON`)
Every compliance evaluation MUST return a validated Pydantic/TypeScript JSON payload:
```json
{
  "complianceScore": 88,
  "verdict": "PASS_WITH_WARNINGS",
  "violations": [
    {
      "timestampSec": 14,
      "severity": "CRITICAL",
      "category": "BANNED_KEYWORD",
      "evidence": "Detected prohibited claim in transcript",
      "suggestion": "Replace absolute medical claim with approved brand tagline"
    }
  ],
  "fallbackUsed": false
}
```

## 3. Mandatory Fallback & Evaluation Dataset (Defense-Proof)
- **Timeout / Rate-Limit Fallback:** If the external LLM API times out (`> 10s`) or returns `429/5xx`, gracefully fall back to deterministic **Rule-Based Banned-Keyword + Metadata Sanity Check** (`fallbackUsed: true`) — NEVER block KOC video submission during live TDA Defense!
- **Evaluation Dataset:** Maintain `apps/ai-worker/tests/eval_dataset.json` with at least 10 labeled samples (clean scripts, banned claims, wrong aspect ratio, missing required hashtags) and assert precision/recall in Pytest.

## 4. SyncBot AI Copilot (`READ-ONLY` Invariant)
- SyncBot queries live grounded DB summaries (campaign progress, upcoming deadlines, expiring Ad Rights, unresolved comments) scoped strictly by `CurrentUser` RBAC.
- **HARD RULE:** SyncBot MUST NEVER mutate `CampaignBooking`, `VideoSubmission`, `AdUsageRight`, or `Payout` records. All state transitions require explicit human confirmation.
