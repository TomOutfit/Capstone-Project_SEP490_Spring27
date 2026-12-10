# KOC-Sync — Thiết kế UI/UX & Design System (Phase 3)

> **Tham chiếu:** [erd.md](./erd.md) | [api-spec.md](./api-spec.md)  
> **Mục tiêu:** Thống nhất ngôn ngữ thiết kế, token màu/chữ, cấu trúc điều hướng và wireframe cho **Web Control Tower (Next.js)** và **Mobile KOC App (Flutter)** trước khi dựng giao diện.

---

## 1. Design System & Tokens (Dùng chung Web & Mobile)

### 1.1. Bảng màu (Color Palette)

| Nhóm | Token | Hex | Mục đích sử dụng |
| :--- | :--- | :--- | :--- |
| **Brand Primary** | `primary-600` | `#4F46E5` *(Indigo)* | Nút hành động chính (Approve, Submit, Generate VietQR), active tab |
| **Brand Hover/Dark** | `primary-700` | `#4338CA` | Hover state, header nhấn |
| **Surface / Background** | `bg-canvas` | `#F8FAFC` | Nền trang chính (Slate 50) |
| **Card / Panel** | `bg-surface` | `#FFFFFF` | Nền card, modal, drawer |
| **Border / Divider** | `border-subtle` | `#E2E8F0` | Viền bảng, card, input |
| **Text Primary** | `text-main` | `#0F172A` | Tiêu đề, nội dung chính |
| **Text Secondary** | `text-muted` | `#64748B` | Nhãn phụ, timestamp, metadata |

### 1.2. Semantic Status Badges (Khớp 1-1 với State Machine)

| Trạng thái | Màu nền | Màu chữ | Áp dụng cho |
| :--- | :--- | :--- | :--- |
| **Neutral / Pending** | `#F1F5F9` | `#475569` | `INVITED`, `PENDING`, `PENDING_REVIEW`, `UNVERIFIED` |
| **In Progress / Info** | `#DBEAFE` | `#1D4ED8` | `BRIEF_ACCEPTED`, `DRAFTING`, `IN_REVIEW`, `VIETQR_GENERATED` |
| **Warning / Action Needed** | `#FEF3C7` | `#B45309` | `REVISION_REQUESTED`, `CHANGES_REQUESTED`, `EXPIRING_SOON` |
| **Success / Done** | `#DCFCE7` | `#15803D` | `APPROVED`, `PUBLISHED`, `PAID`, `ACTIVE`, `VERIFIED` |
| **Danger / Blocked** | `#FEE2E2` | `#B91C1C` | `EXPIRED`, `CANCELLED`, `DISPUTED` |

### 1.3. Typography & Spacing
- **Font:** `Inter` (Web) / `Roboto` hoặc `Inter` (Flutter) — hỗ trợ tốt tiếng Việt có dấu.
- **Số liệu & Thời gian (`timestamp_sec`, tiền VND, KPI):** Dùng `tabular-nums` để căn thẳng cột khi hiển thị `00:12`, `2,500,000 đ`.
- **Border Radius:** `8px` (button/input), `12px` (card), `9999px` (status pill/avatar).

---

## 2. Web Control Tower (Next.js + Tailwind + shadcn/ui)

Dành cho **Brand Manager**, **Campaign Staff** và **Admin**.

### 2.1. Sitemap & Điều hướng (Sidebar trái cố định)
1. **Dashboard (`/`)** — Tổng quan KPI, cảnh báo deadline & bản quyền Ads sắp hết hạn.
2. **Campaigns (`/campaigns`)** — Danh sách chiến dịch, tạo mới, vào chi tiết Booking Funnel.
3. **Video Review (`/reviews`)** — Hàng đợi video `PENDING_REVIEW` & màn hình kiểm duyệt theo giây.
4. **Ad Usage Rights (`/rights`)** — Theo dõi bản quyền `ACTIVE` / `EXPIRING_SOON` / `EXPIRED` & gia hạn.
5. **Affiliate & Payouts (`/payouts`)** — Đối soát link/metrics Affiliate & sinh/xác nhận thanh toán VietQR.
6. **KOC Directory (`/kocs`)** — Tìm kiếm & mời KOC theo niche, followers, engagement rate.
7. **Admin & Audit Logs (`/admin`)** *(chỉ `ADMIN`)* — Quản lý user & lịch sử thao tác.

---

### 2.2. Wireframe Màn hình Trọng tâm: Video Versioning & Timestamp Review

Đây là màn hình cốt lõi nhất của Web Control Tower (`/bookings/:id/review`):

```text
+-----------------------------------------------------------------------------------+
| < Back to Campaign   Cocoon Bí Đao — KOC: @linh.beauty   [v1] [v2 (Latest) *]     |
+-----------------------------------------+-----------------------------------------+
|                                         |  AI Compliance Check: PASSED (94/100)    |
|        +-----------------------+        |  [x] Có hashtag #CocoonVietnam          |
|        |                       |        |  [x] Không chứa từ cấm quảng cáo        |
|        |     VIDEO PLAYER      |        +-----------------------------------------+
|        |       (9:16)          |        |  Timestamp Comments (v2)   Filter: All  |
|        |                       |        |  -------------------------------------  |
|        +-----------------------+        |  [00:12] Staff Lan · Unresolved         |
|  [Play] 00:12 / 00:45  [x1.0]           |  "Giữ sản phẩm lâu hơn 2s để rõ nhãn"   |
|  Timeline: ==*========*============     |  -> Reply...              [Resolve]     |
|              ^00:12   ^00:28            |                                         |
|                                         |  [00:28] Brand Minh · Resolved          |
|  Caption dự kiến:                       |  "Ánh sáng đoạn này ổn rồi nhé"         |
|  "Review chống nắng Cocoon #Cocoon..."  +-----------------------------------------+
|                                         |  + Comment tại 00:12: [______________]  |
|                                         |  [Request Changes]   [Approve Video v2] |
+-----------------------------------------+-----------------------------------------+
```

**Tương tác UX bắt buộc:**
- Click vào badge `[00:12]` trên comment → Video Player tự động seek đúng tới giây `12` và pause.
- Click lên thanh timeline hoặc bấm nút "Comment tại giây hiện tại" → tự điền `timestampSec` của player vào ô nhập comment.
- Chuyển tab `[v1]` / `[v2]` để đối chiếu nhanh các comment đã được KOC sửa ở bản mới.
- Nút `[Approve Video v2]` chỉ bật (enabled) cho `BRAND_MANAGER` / `ADMIN` và cảnh báo nếu vẫn còn comment `Unresolved`.

---

### 2.3. Wireframe Booking Funnel & VietQR Payouts

- **Booking Funnel (`/campaigns/:id`):** Hỗ trợ 2 chế độ xem: **Kanban** (8 cột theo `booking_status`) và **Table** (có filter theo trạng thái, cảnh báo đỏ nếu quá `draft_deadline`).
- **VietQR Payouts (`/payouts`):**
  - Bảng milestone (`50% Deposit` / `50% Final Acceptance`) kèm badge đối soát Affiliate (`VERIFIED` mới mở khóa thanh toán cuối nếu chiến dịch có gắn Affiliate).
  - Bấm `Generate VietQR` → mở Modal hiển thị mã QR chuẩn VietQR (`bank_bin`, `bank_account`, `amount_vnd`, nội dung chuyển khoản) → sau khi chuyển khoản nhập `transaction_ref` để bấm `Mark as Paid`.

---

## 3. Mobile KOC App (Flutter — Material 3)

Dành cho **KOC**, thiết kế theo cấu trúc **4 Bottom Navigation Tabs** (kế thừa từ [Draft_KOC-Sync/README.md](../../Draft_KOC-Sync/README.md)):

| Tab | Tên hiển thị | Chức năng chính |
| :---: | :--- | :--- |
| **1** | **Briefs** | Xem lời mời (`INVITED`), đọc tóm tắt brief, deadline, phí thỏa thuận, bấm `Accept & Sign Brief` hoặc `Decline`. |
| **2** | **Upload** | Chọn booking đang `BRIEF_ACCEPTED` / `REVISION_REQUESTED`, chọn video từ máy, nhập caption, xem tiến độ upload Presigned URL & kết quả AI pre-check. |
| **3** | **Revisions** | Xem danh sách comment theo mốc giây (`00:12`), bấm vào comment để nhảy video tới đúng giây đó, đánh dấu đã sửa (`Resolve`), và ký xác nhận **Ad Usage Rights** (`Consent`). |
| **4** | **Payouts & Bot** | Theo dõi 2 milestone thanh toán (`50% Deposit`, `50% Final`), xem thông tin tài khoản VietQR nhận tiền, nộp ảnh chứng từ Affiliate, và mở chat **AI `KOC-Bot`**. |

### Luồng tương tác chính trên Mobile (Happy Path của KOC)

```mermaid
flowchart LR
    A[Tab 1: Briefs\nNhận lời mời] --> B[Bấm Accept Brief\nKý xác nhận]
    B --> C[Tab 2: Upload\nNộp Video v1 + Caption]
    C --> D{Brand Review}
    D -- Cần sửa --> E[Tab 3: Revisions\nXem comment theo giây]
    E --> F[Upload Video v2]
    F --> D
    D -- Approved --> G[Tab 3: Ký Ad Usage Rights\n& Nộp link Published]
    G --> H[Tab 4: Payouts\nNhận tiền qua VietQR]
```

### Nguyên tắc UX cho Mobile (KOC-first)
- **One-tap Timestamp Jump:** Trên màn hình Revisions, danh sách comment nằm ngay dưới Player 9:16; chạm vào comment `00:12` là video nhảy ngay đến `00:12`.
- **Upload Resumable / Progress rõ ràng:** Hiển thị `%` upload trực tiếp lên S3/MinIO, không khóa màn hình đột ngột.
- **Push / In-app Notification Badge:** Chấm đỏ trên tab tương ứng khi có lời mời mới (`Briefs`), comment mới (`Revisions`), hoặc tiền đã chuyển (`Payouts`).

---

## 4. Gate Review Checklist (Trước khi dựng khung code `Product/`)

Kiểm tra đối chiếu cả 3 tài liệu thiết kế ([erd.md](./erd.md), [api-spec.md](./api-spec.md), [ui-ux-spec.md](./ui-ux-spec.md)):

- [x] **Giai đoạn 1 (ERD & State Machine):** Đã chốt 13 bảng PostgreSQL (gồm Affiliate & Notifications) + 4 State Machine + 3 quy tắc nghiệp vụ.
- [x] **Giai đoạn 2 (API Contract & RBAC):** Đã chốt Base URL, Response Envelope, Error Codes, RBAC 4 roles và danh sách endpoint đầy đủ.
- [x] **Giai đoạn 3 (UI/UX & Design System):** Đã chốt Color/Status Tokens, Sitemap Web Control Tower, Wireframe Video Versioning theo giây, và Flow 4 tab Flutter App.
- [ ] **Giai đoạn 4 (Sẵn sàng dựng khung code tháng 12):** Tạo cấu trúc thư mục `Product/apps/api`, `Product/apps/web`, `Product/apps/mobile`, `Product/infra/docker-compose.yml` và phân chia module cho 5 thành viên.

---

## 5. Tiêu chuẩn Giao diện Bản Hoàn Chỉnh (Creative & Defense-Ready UI)

> **Lưu ý từ review bản Draft:** Khung `apps/web` hiện tại chỉ là skeleton định tuyến. Bản hoàn chỉnh tuyệt đối **không** dùng layout text đơn điệu kiểu CRUD cơ bản, mà phải đạt chuẩn **Creator Studio Control Tower** (tham khảo độ hoàn thiện tương tác từ [Draft_KOC-Sync/web/index.html](../../Draft_KOC-Sync/web/index.html) kết hợp Tailwind + `shadcn/ui` + `lucide-react`):

1. **Dashboard dạng Bento Grid có chiều sâu:**
   - Card KPI có sparkline/biểu đồ mini, thanh tiến độ ngân sách & tỷ lệ đúng hạn, danh sách cảnh báo nóng (`EXPIRING_SOON`, `REVISION_REQUESTED`) bấm vào nhảy thẳng tới xử lý.
2. **Màn Video Review theo phong cách "Cinema Studio" (Nền tối tập trung):**
   - Khu vực Player 9:16 dùng nền studio tối (`#0B0F19`) để nổi bật video của KOC, đi kèm **Interactive Marker Timeline** (ghim mốc giây `00:12`, `00:28` phát sáng khi hover/click) và nút **So sánh `v1` vs `v2`**.
3. **Ad Usage Rights Radar:**
   - Hiển thị thanh đếm ngược ngày còn lại của bản quyền Ads theo mức độ khẩn cấp (xanh → vàng `<= 14d` → đỏ `EXPIRED`) kèm Drawer gia hạn nhanh 1 chạm.
4. **VietQR Payout & Affiliate Lightbox:**
   - Thẻ thanh toán thiết kế như thẻ ngân hàng/hóa đơn chuyên nghiệp, modal hiển thị mã VietQR sắc nét kèm nút copy nội dung chuyển khoản và xem ảnh chứng từ Affiliate phóng to.
5. **AI `KOC-Bot` Command Drawer (`Ctrl/Cmd + K`):**
   - Tích hợp nút mở nhanh trợ lý AI ở góc dưới hoặc thanh topbar, có sẵn prompt gợi ý theo ngữ cảnh chiến dịch đang mở.
6. **Micro-interactions & Polish:**
   - Active state rõ ràng trên sidebar, skeleton loading khi fetch API, toast notification mượt, empty state có minh họa và nút CTA rõ ràng.
