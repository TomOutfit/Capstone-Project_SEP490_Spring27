-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('ADMIN', 'BRAND_MANAGER', 'CAMPAIGN_STAFF', 'KOC');

-- CreateEnum
CREATE TYPE "BookingStatus" AS ENUM ('INVITED', 'BRIEF_ACCEPTED', 'DRAFTING', 'IN_REVIEW', 'REVISION_REQUESTED', 'APPROVED', 'PUBLISHED', 'PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "VideoStatus" AS ENUM ('PENDING_REVIEW', 'CHANGES_REQUESTED', 'APPROVED');

-- CreateEnum
CREATE TYPE "RightsStatus" AS ENUM ('ACTIVE', 'EXPIRING_SOON', 'EXPIRED');

-- CreateEnum
CREATE TYPE "PayoutStatus" AS ENUM ('PENDING', 'VIETQR_GENERATED', 'PAID');

-- CreateEnum
CREATE TYPE "VerificationStatus" AS ENUM ('UNVERIFIED', 'VERIFIED', 'DISPUTED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "full_name" VARCHAR(120) NOT NULL,
    "email" VARCHAR(150) NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role" "UserRole" NOT NULL DEFAULT 'KOC',
    "avatar_url" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "koc_profiles" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "handle_tiktok" VARCHAR(100),
    "followers_count" INTEGER NOT NULL DEFAULT 0,
    "engagement_rate" DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    "niche" VARCHAR(80),
    "bank_bin" VARCHAR(20),
    "bank_account" VARCHAR(40),

    CONSTRAINT "koc_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "campaigns" (
    "id" UUID NOT NULL,
    "brand_name" VARCHAR(120) NOT NULL,
    "title" VARCHAR(200) NOT NULL,
    "brief_summary" TEXT NOT NULL,
    "budget_vnd" DECIMAL(15,2) NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "campaigns_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "campaign_bookings" (
    "id" UUID NOT NULL,
    "campaign_id" UUID NOT NULL,
    "koc_id" UUID NOT NULL,
    "agreed_fee_vnd" DECIMAL(15,2) NOT NULL,
    "draft_deadline" TIMESTAMPTZ,
    "publish_deadline" TIMESTAMPTZ,
    "status" "BookingStatus" NOT NULL DEFAULT 'INVITED',
    "brief_signed_at" TIMESTAMPTZ,
    "published_url" TEXT,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "campaign_bookings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "video_submissions" (
    "id" UUID NOT NULL,
    "booking_id" UUID NOT NULL,
    "version_number" INTEGER NOT NULL,
    "storage_key" TEXT NOT NULL,
    "video_url" TEXT NOT NULL,
    "thumbnail_url" TEXT,
    "duration_sec" INTEGER NOT NULL,
    "file_size_bytes" BIGINT,
    "mime_type" VARCHAR(60),
    "caption_text" TEXT,
    "ai_compliance" JSONB,
    "status" "VideoStatus" NOT NULL DEFAULT 'PENDING_REVIEW',
    "reviewed_by" UUID,
    "reviewed_at" TIMESTAMPTZ,
    "submitted_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "video_submissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "video_comments" (
    "id" UUID NOT NULL,
    "submission_id" UUID NOT NULL,
    "parent_comment_id" UUID,
    "author_id" UUID,
    "timestamp_sec" INTEGER NOT NULL,
    "comment_text" TEXT NOT NULL,
    "is_resolved" BOOLEAN NOT NULL DEFAULT false,
    "resolved_by" UUID,
    "resolved_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "video_comments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ad_usage_rights" (
    "id" UUID NOT NULL,
    "booking_id" UUID NOT NULL,
    "channels" TEXT[],
    "start_date" DATE NOT NULL,
    "expiry_date" DATE NOT NULL,
    "status" "RightsStatus" NOT NULL DEFAULT 'ACTIVE',
    "consent_signed_at" TIMESTAMPTZ,
    "renewal_count" INTEGER NOT NULL DEFAULT 0,
    "auto_alert_sent" BOOLEAN NOT NULL DEFAULT false,
    "last_alert_sent_at" TIMESTAMPTZ,
    "notes" TEXT,

    CONSTRAINT "ad_usage_rights_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "affiliate_links" (
    "id" UUID NOT NULL,
    "booking_id" UUID NOT NULL,
    "platform" VARCHAR(40) NOT NULL,
    "tracking_code" VARCHAR(80) NOT NULL,
    "short_url" TEXT NOT NULL,
    "target_url" TEXT NOT NULL,
    "commission_rate" DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "affiliate_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "affiliate_metrics" (
    "id" UUID NOT NULL,
    "affiliate_link_id" UUID NOT NULL,
    "reported_date" DATE NOT NULL,
    "clicks" INTEGER NOT NULL DEFAULT 0,
    "orders_count" INTEGER NOT NULL DEFAULT 0,
    "gmv_vnd" DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    "commission_vnd" DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    "verification_status" "VerificationStatus" NOT NULL DEFAULT 'UNVERIFIED',
    "evidence_url" TEXT,
    "verified_by" UUID,
    "verified_at" TIMESTAMPTZ,

    CONSTRAINT "affiliate_metrics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payouts" (
    "id" UUID NOT NULL,
    "booking_id" UUID NOT NULL,
    "milestone_name" VARCHAR(80) NOT NULL,
    "amount_vnd" DECIMAL(15,2) NOT NULL,
    "vietqr_payload" TEXT,
    "status" "PayoutStatus" NOT NULL DEFAULT 'PENDING',
    "transaction_ref" VARCHAR(100),
    "proof_url" TEXT,
    "approved_by" UUID,
    "paid_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payouts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "type" VARCHAR(40) NOT NULL,
    "title" VARCHAR(160) NOT NULL,
    "body" TEXT NOT NULL,
    "entity_type" VARCHAR(60),
    "entity_id" UUID,
    "is_read" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_messages" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "booking_id" UUID,
    "sender_role" VARCHAR(20) NOT NULL,
    "content" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ai_messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_logs" (
    "id" BIGSERIAL NOT NULL,
    "actor_id" UUID,
    "action" VARCHAR(80) NOT NULL,
    "entity_type" VARCHAR(60) NOT NULL,
    "entity_id" UUID,
    "metadata" JSONB,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "koc_profiles_user_id_key" ON "koc_profiles"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "campaign_bookings_campaign_id_koc_id_key" ON "campaign_bookings"("campaign_id", "koc_id");

-- CreateIndex
CREATE UNIQUE INDEX "video_submissions_booking_id_version_number_key" ON "video_submissions"("booking_id", "version_number");

-- CreateIndex
CREATE UNIQUE INDEX "ad_usage_rights_booking_id_key" ON "ad_usage_rights"("booking_id");

-- CreateIndex
CREATE UNIQUE INDEX "affiliate_links_tracking_code_key" ON "affiliate_links"("tracking_code");

-- CreateIndex
CREATE UNIQUE INDEX "affiliate_metrics_affiliate_link_id_reported_date_key" ON "affiliate_metrics"("affiliate_link_id", "reported_date");

-- AddForeignKey
ALTER TABLE "koc_profiles" ADD CONSTRAINT "koc_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "campaign_bookings" ADD CONSTRAINT "campaign_bookings_campaign_id_fkey" FOREIGN KEY ("campaign_id") REFERENCES "campaigns"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "campaign_bookings" ADD CONSTRAINT "campaign_bookings_koc_id_fkey" FOREIGN KEY ("koc_id") REFERENCES "koc_profiles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_submissions" ADD CONSTRAINT "video_submissions_booking_id_fkey" FOREIGN KEY ("booking_id") REFERENCES "campaign_bookings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_submissions" ADD CONSTRAINT "video_submissions_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_comments" ADD CONSTRAINT "video_comments_submission_id_fkey" FOREIGN KEY ("submission_id") REFERENCES "video_submissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_comments" ADD CONSTRAINT "video_comments_parent_comment_id_fkey" FOREIGN KEY ("parent_comment_id") REFERENCES "video_comments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_comments" ADD CONSTRAINT "video_comments_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "video_comments" ADD CONSTRAINT "video_comments_resolved_by_fkey" FOREIGN KEY ("resolved_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ad_usage_rights" ADD CONSTRAINT "ad_usage_rights_booking_id_fkey" FOREIGN KEY ("booking_id") REFERENCES "campaign_bookings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "affiliate_links" ADD CONSTRAINT "affiliate_links_booking_id_fkey" FOREIGN KEY ("booking_id") REFERENCES "campaign_bookings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "affiliate_metrics" ADD CONSTRAINT "affiliate_metrics_affiliate_link_id_fkey" FOREIGN KEY ("affiliate_link_id") REFERENCES "affiliate_links"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "affiliate_metrics" ADD CONSTRAINT "affiliate_metrics_verified_by_fkey" FOREIGN KEY ("verified_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payouts" ADD CONSTRAINT "payouts_booking_id_fkey" FOREIGN KEY ("booking_id") REFERENCES "campaign_bookings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payouts" ADD CONSTRAINT "payouts_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_messages" ADD CONSTRAINT "ai_messages_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_messages" ADD CONSTRAINT "ai_messages_booking_id_fkey" FOREIGN KEY ("booking_id") REFERENCES "campaign_bookings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

