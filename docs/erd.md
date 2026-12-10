# KOC-Sync — Thiết kế Database (ERD) & State Machine (Phase 1)

> **Tài liệu này mở rộng từ bản nháp:** [Draft_KOC-Sync/database/schema.sql](../../Draft_KOC-Sync/database/schema.sql)  
> **Mục tiêu:** Chốt mô hình dữ liệu chuẩn PostgreSQL (13 bảng) và quy tắc chuyển trạng thái (State Machine) trước khi viết migration trong `Product/apps/api`.

---

## 1. Tổng quan nâng cấp so với bản nháp (`schema.sql` v0.1)

Bản nháp hiện có **9 bảng**: `users`, `koc_profiles`, `campaigns`, `campaign_bookings`, `video_submissions`, `video_comments`, `ad_usage_rights`, `payouts`, `audit_logs`.

Để giải quyết trọn vẹn 4 bài toán của đề tài KOC-Sync, thiết kế v1.0 bổ sung và chuẩn hóa các phần sau:

| Hạng mục | Thay đổi / Bổ sung | Lý do nghiệp vụ |
| :--- | :--- | :--- |
| **Affiliate Performance** | Thêm 2 bảng `affiliate_links` & `affiliate_metrics` | Giải quyết bài toán *"unverified Affiliate performance"* (lưu link/mã tracking, clicks, orders, GMV và trạng thái đối soát `UNVERIFIED` / `VERIFIED` / `DISPUTED`). |
| **Video Versioning & Review** | Bổ sung `storage_key`, `thumbnail_url`, `file_size_bytes`, `mime_type`, `caption_text`, `reviewed_by`, `reviewed_at` vào `video_submissions`; thêm `parent_comment_id`, `resolved_by`, `resolved_at` vào `video_comments` | Hỗ trợ upload qua Presigned URL (S3/MinIO), AI check caption/compliance, và hội thoại trả lời theo từng mốc giây (`timestamp_sec`). |
| **Ad Usage Rights** | Bổ sung `consent_signed_at`, `renewal_count`, `last_alert_sent_at`, `notes` vào `ad_usage_rights` | Lưu bằng chứng KOC đồng ý bản quyền chạy Ads và theo dõi lịch sử nhắc gia hạn. |
| **Notifications** | Thêm bảng `notifications` | Hỗ trợ nhắc deadline nộp draft, thông báo comment mới, cảnh báo bản quyền `EXPIRING_SOON`, và cập nhật VietQR payout. |
| **AI Assistant (`KOC-Bot`)** | Thêm bảng `ai_messages` | Lưu lịch sử hỏi-đáp giữa KOC/Brand với `KOC-Bot` gắn theo `booking_id` (tùy chọn). |
| **Trạng thái hủy** | Bổ sung `CANCELLED` vào `booking_status` | Xử lý trường hợp KOC từ chối lời mời hoặc Brand hủy booking trước khi thanh toán. |

---

## 2. Sơ đồ Thực thể Kết hợp (ERD)

```mermaid
erDiagram
    users ||--o| koc_profiles : "has profile (if KOC)"
    users ||--o{ campaigns : "creates"
    users ||--o{ video_comments : "authors"
    users ||--o{ notifications : "receives"
    users ||--o{ ai_messages : "chats"
    users ||--o{ audit_logs : "performs"

    campaigns ||--o{ campaign_bookings : "has"
    koc_profiles ||--o{ campaign_bookings : "participates"

    campaign_bookings ||--o{ video_submissions : "has versions"
    campaign_bookings ||--o| ad_usage_rights : "grants"
    campaign_bookings ||--o{ payouts : "triggers"
    campaign_bookings ||--o{ affiliate_links : "tracks"

    video_submissions ||--o{ video_comments : "receives"
    video_comments ||--o{ video_comments : "replies"

    affiliate_links ||--o{ affiliate_metrics : "records daily/campaign"
```

---

## 3. Chi tiết các Bảng & Trường dữ liệu (v1.0)

### 3.1. Nhóm Tài khoản & Chiến dịch

1. **`users`**
   - `id` (`UUID`, PK)
   - `full_name` (`VARCHAR(120)`, NOT NULL)
   - `email` (`VARCHAR(150)`, UNIQUE, NOT NULL)
   - `password_hash` (`TEXT`, NOT NULL)
   - `role` (`user_role`: `'ADMIN' | 'BRAND_MANAGER' | 'CAMPAIGN_STAFF' | 'KOC'`)
   - `avatar_url` (`TEXT`)
   - `is_active` (`BOOLEAN`, DEFAULT `TRUE`)
   - `created_at` (`TIMESTAMPTZ`)

2. **`koc_profiles`**
   - `id` (`UUID`, PK)
   - `user_id` (`UUID`, UNIQUE, FK → `users.id`)
   - `handle_tiktok` (`VARCHAR(100)`)
   - `followers_count` (`INT`, DEFAULT `0`)
   - `engagement_rate` (`NUMERIC(5,2)`, DEFAULT `0.00`)
   - `niche` (`VARCHAR(80)`)
   - `bank_bin` (`VARCHAR(20)`) — *Mã ngân hàng chuẩn VietQR (VD: 970436 - Vietcombank)*
   - `bank_account` (`VARCHAR(40)`)

3. **`campaigns`**
   - `id` (`UUID`, PK)
   - `brand_name` (`VARCHAR(120)`, NOT NULL)
   - `title` (`VARCHAR(200)`, NOT NULL)
   - `brief_summary` (`TEXT`, NOT NULL)
   - `budget_vnd` (`NUMERIC(15,2)`, NOT NULL)
   - `start_date` (`DATE`, NOT NULL)
   - `end_date` (`DATE`, NOT NULL)
   - `created_by` (`UUID`, FK → `users.id`)
   - `created_at` (`TIMESTAMPTZ`)

4. **`campaign_bookings`**
   - `id` (`UUID`, PK)
   - `campaign_id` (`UUID`, FK → `campaigns.id`)
   - `koc_id` (`UUID`, FK → `koc_profiles.id`)
   - `agreed_fee_vnd` (`NUMERIC(15,2)`, NOT NULL)
   - `draft_deadline` (`TIMESTAMPTZ`) — *Mốc deadline nộp bản nháp đầu tiên*
   - `publish_deadline` (`TIMESTAMPTZ`) — *Mốc deadline đăng bài chính thức*
   - `status` (`booking_status`, DEFAULT `'INVITED'`)
   - `brief_signed_at` (`TIMESTAMPTZ`)
   - `published_url` (`TEXT`) — *Link bài đăng thực tế trên TikTok/Facebook*
   - `updated_at` (`TIMESTAMPTZ`)
   - **Constraint:** `UNIQUE (campaign_id, koc_id)`

---

### 3.2. Nhóm Video Versioning & Kiểm duyệt theo giây

5. **`video_submissions`**
   - `id` (`UUID`, PK)
   - `booking_id` (`UUID`, FK → `campaign_bookings.id`)
   - `version_number` (`INT`, NOT NULL) — *Tăng dần: 1, 2, 3...*
   - `storage_key` (`TEXT`, NOT NULL) — *Key trên S3/MinIO*
   - `video_url` (`TEXT`, NOT NULL)
   - `thumbnail_url` (`TEXT`)
   - `duration_sec` (`INT`, NOT NULL)
   - `file_size_bytes` (`BIGINT`)
   - `mime_type` (`VARCHAR(60)`)
   - `caption_text` (`TEXT`) — *Caption & hashtag dự kiến để AI kiểm tra compliance*
   - `ai_compliance` (`JSONB`) — *VD: `{"passed": true, "flags": [], "caption_score": 92}`*
   - `status` (`video_status`, DEFAULT `'PENDING_REVIEW'`)
   - `reviewed_by` (`UUID`, FK → `users.id`)
   - `reviewed_at` (`TIMESTAMPTZ`)
   - `submitted_at` (`TIMESTAMPTZ`)
   - **Constraint:** `UNIQUE (booking_id, version_number)`

6. **`video_comments`**
   - `id` (`UUID`, PK)
   - `submission_id` (`UUID`, FK → `video_submissions.id`)
   - `parent_comment_id` (`UUID`, FK → `video_comments.id`, NULLABLE) — *Hỗ trợ reply theo thread*
   - `author_id` (`UUID`, FK → `users.id`)
   - `timestamp_sec` (`INT`, NOT NULL) — *Mốc giây trên video (VD: `12` = `00:12`)*
   - `comment_text` (`TEXT`, NOT NULL)
   - `is_resolved` (`BOOLEAN`, DEFAULT `FALSE`)
   - `resolved_by` (`UUID`, FK → `users.id`)
   - `resolved_at` (`TIMESTAMPTZ`)
   - `created_at` (`TIMESTAMPTZ`)

---

### 3.3. Nhóm Bản quyền Ads, Affiliate & Thanh toán VietQR

7. **`ad_usage_rights`**
   - `id` (`UUID`, PK)
   - `booking_id` (`UUID`, UNIQUE, FK → `campaign_bookings.id`)
   - `channels` (`TEXT[]`, NOT NULL) — *VD: `{'TikTok Spark Ads', 'Meta Ads'}`*
   - `start_date` (`DATE`, NOT NULL)
   - `expiry_date` (`DATE`, NOT NULL)
   - `status` (`rights_status`, DEFAULT `'ACTIVE'`)
   - `consent_signed_at` (`TIMESTAMPTZ`) — *Thời điểm KOC xác nhận cấp quyền trên App*
   - `renewal_count` (`INT`, DEFAULT `0`)
   - `auto_alert_sent` (`BOOLEAN`, DEFAULT `FALSE`)
   - `last_alert_sent_at` (`TIMESTAMPTZ`)
   - `notes` (`TEXT`)

8. **`affiliate_links`** *(Mới)*
   - `id` (`UUID`, PK)
   - `booking_id` (`UUID`, FK → `campaign_bookings.id`)
   - `platform` (`VARCHAR(40)`, NOT NULL) — *`'TIKTOK_SHOP' | 'SHOPEE' | 'LAZADA' | 'CUSTOM'`*
   - `tracking_code` (`VARCHAR(80)`, UNIQUE, NOT NULL)
   - `short_url` (`TEXT`, NOT NULL)
   - `target_url` (`TEXT`, NOT NULL)
   - `commission_rate` (`NUMERIC(5,2)`, DEFAULT `0.00`)
   - `created_at` (`TIMESTAMPTZ`)

9. **`affiliate_metrics`** *(Mới)*
   - `id` (`UUID`, PK)
   - `affiliate_link_id` (`UUID`, FK → `affiliate_links.id`)
   - `reported_date` (`DATE`, NOT NULL)
   - `clicks` (`INT`, DEFAULT `0`)
   - `orders_count` (`INT`, DEFAULT `0`)
   - `gmv_vnd` (`NUMERIC(15,2)`, DEFAULT `0.00`)
   - `commission_vnd` (`NUMERIC(15,2)`, DEFAULT `0.00`)
   - `verification_status` (`VARCHAR(20)`, DEFAULT `'UNVERIFIED'`) — *`'UNVERIFIED' | 'VERIFIED' | 'DISPUTED'`*
   - `evidence_url` (`TEXT`) — *Ảnh chụp báo cáo hoặc file đối soát*
   - `verified_by` (`UUID`, FK → `users.id`)
   - `verified_at` (`TIMESTAMPTZ`)
   - **Constraint:** `UNIQUE (affiliate_link_id, reported_date)`

10. **`payouts`**
    - `id` (`UUID`, PK)
    - `booking_id` (`UUID`, FK → `campaign_bookings.id`)
    - `milestone_name` (`VARCHAR(80)`, NOT NULL) — *VD: `'50% Deposit'` / `'50% Final Acceptance'`*
    - `amount_vnd` (`NUMERIC(15,2)`, NOT NULL)
    - `vietqr_payload` (`TEXT`)
    - `status` (`payout_status`, DEFAULT `'PENDING'`)
    - `transaction_ref` (`VARCHAR(100)`) — *Mã giao dịch ngân hàng khi đã chuyển*
    - `proof_url` (`TEXT`)
    - `approved_by` (`UUID`, FK → `users.id`)
    - `paid_at` (`TIMESTAMPTZ`)
    - `created_at` (`TIMESTAMPTZ`)

---

### 3.4. Nhóm Thông báo, AI & Audit

11. **`notifications`** *(Mới)*
    - `id` (`UUID`, PK)
    - `user_id` (`UUID`, FK → `users.id`)
    - `type` (`VARCHAR(40)`, NOT NULL) — *`'BOOKING_INVITE' | 'DEADLINE_REMINDER' | 'VIDEO_COMMENT' | 'VIDEO_STATUS' | 'RIGHTS_EXPIRING' | 'PAYOUT_UPDATE'`*
    - `title` (`VARCHAR(160)`, NOT NULL)
    - `body` (`TEXT`, NOT NULL)
    - `entity_type` (`VARCHAR(60)`)
    - `entity_id` (`UUID`)
    - `is_read` (`BOOLEAN`, DEFAULT `FALSE`)
    - `created_at` (`TIMESTAMPTZ`)

12. **`ai_messages`** *(Mới)*
    - `id` (`UUID`, PK)
    - `user_id` (`UUID`, FK → `users.id`)
    - `booking_id` (`UUID`, FK → `campaign_bookings.id`, NULLABLE)
    - `sender_role` (`VARCHAR(20)`, NOT NULL) — *`'USER' | 'ASSISTANT'`*
    - `content` (`TEXT`, NOT NULL)
    - `created_at` (`TIMESTAMPTZ`)

13. **`audit_logs`**
    - `id` (`BIGSERIAL`, PK)
    - `actor_id` (`UUID`, FK → `users.id`)
    - `action` (`VARCHAR(80)`, NOT NULL)
    - `entity_type` (`VARCHAR(60)`, NOT NULL)
    - `entity_id` (`UUID`)
    - `metadata` (`JSONB`)
    - `created_at` (`TIMESTAMPTZ`)

---

## 4. State Machine (Luồng chuyển trạng thái)

### 4.1. `booking_status` (Luồng chính của 1 KOC trong chiến dịch)

```mermaid
stateDiagram-v2
    [*] --> INVITED : Brand/Staff mời KOC
    INVITED --> BRIEF_ACCEPTED : KOC đồng ý & ký brief
    INVITED --> CANCELLED : KOC từ chối / Brand hủy
    BRIEF_ACCEPTED --> DRAFTING : KOC bắt đầu chuẩn bị nội dung
    DRAFTING --> IN_REVIEW : KOC upload video v1
    IN_REVIEW --> REVISION_REQUESTED : Staff/Brand yêu cầu sửa (kèm timestamp comments)
    REVISION_REQUESTED --> IN_REVIEW : KOC upload video v2+
    IN_REVIEW --> APPROVED : Brand Manager duyệt video
    APPROVED --> PUBLISHED : KOC đăng bài & gắn link published_url
    PUBLISHED --> PAID : Hoàn tất thanh toán 100% milestone
    PAID --> [*]
    CANCELLED --> [*]
```

**Quy tắc đồng bộ giữa các bảng:**
- Khi KOC upload `video_submissions` mới (`v1`, `v2`...) → `video_submissions.status = 'PENDING_REVIEW'` và tự động chuyển `campaign_bookings.status = 'IN_REVIEW'`.
- Khi Staff/Brand đánh dấu `video_submissions.status = 'CHANGES_REQUESTED'` → bắt buộc có ít nhất 1 `video_comments` chưa resolve, đồng thời chuyển `campaign_bookings.status = 'REVISION_REQUESTED'`.
- Khi Brand Manager duyệt `video_submissions.status = 'APPROVED'` → chuyển `campaign_bookings.status = 'APPROVED'`, đồng thời kích hoạt bản ghi `ad_usage_rights` (nếu có điều khoản Ads) và mở khóa tạo `payouts` milestone cuối (`50% Final Acceptance`).

---

### 4.2. `video_status`

```mermaid
stateDiagram-v2
    [*] --> PENDING_REVIEW : KOC submit version mới
    PENDING_REVIEW --> CHANGES_REQUESTED : Có timestamp feedback cần sửa
    PENDING_REVIEW --> APPROVED : Đạt yêu cầu (không còn blocker)
    CHANGES_REQUESTED --> [*] : Kết thúc vòng review của version cũ (chờ version mới)
    APPROVED --> [*]
```

> **Nguyên tắc:** Không sửa đè file của version cũ (`v1`). Khi KOC sửa xong sẽ tạo bản ghi mới (`v2`, `v3`...) để giữ nguyên lịch sử kiểm duyệt và đối chiếu comment.

---

### 4.3. `rights_status` (Bản quyền chạy Quảng cáo)

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : KOC ký xác nhận & video APPROVED
    ACTIVE --> EXPIRING_SOON : Cron job phát hiện còn <= 14 ngày trước expiry_date
    EXPIRING_SOON --> EXPIRED : Quá expiry_date chưa gia hạn
    EXPIRING_SOON --> ACTIVE : Brand & KOC gia hạn (cập nhật expiry_date, renewal_count + 1)
    EXPIRED --> ACTIVE : Gia hạn lại sau khi hết hạn
```

**Quy tắc Cron Job (chạy mỗi ngày 08:00 AM):**
- Còn `<= 14 ngày` (hoặc `<= 7 ngày` mức khẩn) → chuyển `ACTIVE` sang `EXPIRING_SOON`, gửi `notifications` cho `BRAND_MANAGER` & `CAMPAIGN_STAFF`, đặt `auto_alert_sent = TRUE`.
- Quá `expiry_date` → chuyển sang `EXPIRED` và gửi cảnh báo dừng chạy Ads để tránh rủi ro pháp lý.

---

### 4.4. `payout_status` (Thanh toán VietQR)

```mermaid
stateDiagram-v2
    [*] --> PENDING : Tạo milestone thanh toán
    PENDING --> VIETQR_GENERATED : Hệ thống sinh vietqr_payload theo bank_bin + bank_account của KOC
    VIETQR_GENERATED --> PAID : Brand/Kế toán xác nhận đã chuyển khoản (kèm transaction_ref)
    PAID --> [*]
```

---

## 5. Quy tắc Nghiệp vụ Đã Chốt (Finalized Decisions)

1. **Thanh toán 2 Milestone (`50% Deposit` & `50% Final Acceptance`):**
   - Ngay khi KOC chuyển booking sang `BRIEF_ACCEPTED`, hệ thống tự động sinh bản ghi `payouts` đợt 1 (`50% Deposit`, `PENDING`) để Brand có thể cọc trước.
   - Khi KOC `PUBLISHED` bài đăng, hệ thống tự động sinh bản ghi `payouts` đợt 2 (`50% Final Acceptance`, `PENDING`). Booking chỉ chuyển sang `PAID` khi **toàn bộ** milestone đều đạt `PAID`.
2. **Gia hạn Ad Usage Rights (Song song chặt chẽ & linh hoạt):**
   - Mặc định Brand Manager gửi yêu cầu gia hạn (`new_expiry_date`) → KOC bấm xác nhận trên Mobile App (cập nhật `consent_signed_at`, `renewal_count + 1`).
   - Có tùy chọn ghi nhận thỏa thuận ngoài hệ thống (kèm `notes` / bằng chứng trong `audit_logs`) để không bị kẹt quy trình nếu hai bên đã ký phụ lục giấy.
3. **Đối soát Affiliate (`affiliate_metrics`):**
   - Giai đoạn MVP dùng cơ chế **nhập/import CSV + đính kèm ảnh chụp báo cáo (`evidence_url`)** từ sàn, sau đó Brand/Staff đối soát chuyển trạng thái `VERIFIED` hoặc `DISPUTED`.
   - Thiết kế sẵn interface `AffiliateSyncAdapter` ở tầng service để dễ mở rộng kết nối API TikTok Shop / Shopee sau này mà không cần đổi schema.
