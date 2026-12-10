# KOC-Sync — Product Skeleton (Draft v0.1)

> **Lưu ý:** Đây là **khung code cơ bản bản Draft** được dựng theo bộ tài liệu thiết kế trong `docs/` để nhóm 5 thành viên bắt đầu chia module triển khai trong tháng 12.

## Tài liệu thiết kế
- [Kế hoạch tổng thể](../DESIGN_PLAN.md)
- [Phase 1: ERD & State Machine](./docs/erd.md)
- [Phase 2: API Contract & RBAC](./docs/api-spec.md)
- [Phase 3: UI/UX Design System & Wireframes](./docs/ui-ux-spec.md)

## Cấu trúc thư mục
```text
Product/
├── apps/
│   ├── api/       # NestJS Modular Monolith + Prisma (PostgreSQL)
│   ├── web/       # Next.js App Router (Web Control Tower)
│   └── mobile/    # Flutter 3.x (KOC Mobile App - 4 tabs)
├── infra/
│   └── docker-compose.yml  # PostgreSQL, Redis, MinIO (S3 local)
└── docs/          # Tài liệu thiết kế kiến trúc, ERD, API, UI/UX
```

## Khởi chạy Hạ tầng Dev (Draft)
1. Copy `.env.example` thành `.env` và điền thông số phù hợp.
2. Chạy database, cache & object storage:
   ```bash
   docker compose -f infra/docker-compose.yml up -d
   ```
3. Cài đặt dependencies từng app (`apps/api`, `apps/web`, `apps/mobile`) khi bắt đầu sprint code.
