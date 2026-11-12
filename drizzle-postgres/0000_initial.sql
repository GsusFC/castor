CREATE TABLE "account_documents" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"name" text NOT NULL,
	"type" text DEFAULT 'text' NOT NULL,
	"content" text NOT NULL,
	"source_url" text,
	"added_by_id" text,
	"added_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "account_knowledge_base" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"brand_voice" text,
	"bio" text,
	"expertise" text,
	"always_do" text,
	"never_do" text,
	"hashtags" text,
	"default_tone" text DEFAULT 'casual',
	"default_language" text DEFAULT 'en',
	"internal_notes" text,
	"updated_at" timestamp (3) with time zone NOT NULL,
	"updated_by_id" text,
	"created_at" timestamp (3) with time zone NOT NULL,
	CONSTRAINT "account_knowledge_base_account_id_unique" UNIQUE("account_id")
);
--> statement-breakpoint
CREATE TABLE "account_members" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"user_id" text NOT NULL,
	"role" text DEFAULT 'member' NOT NULL,
	"can_edit_context" boolean DEFAULT false NOT NULL,
	"invited_by_id" text,
	"joined_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "accounts" (
	"id" text PRIMARY KEY NOT NULL,
	"fid" integer NOT NULL,
	"username" text NOT NULL,
	"display_name" text,
	"pfp_url" text,
	"signer_uuid" text NOT NULL,
	"signer_status" text DEFAULT 'pending' NOT NULL,
	"type" text DEFAULT 'personal' NOT NULL,
	"voice_mode" text DEFAULT 'auto' NOT NULL,
	"is_premium" boolean DEFAULT false NOT NULL,
	"owner_id" text,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL,
	CONSTRAINT "accounts_fid_unique" UNIQUE("fid")
);
--> statement-breakpoint
CREATE TABLE "ai_generated_casts" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" text NOT NULL,
	"cast_hash" text NOT NULL,
	"status" text DEFAULT 'pending_analysis' NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"analyzed_at" timestamp (3) with time zone,
	CONSTRAINT "ai_generated_casts_cast_hash_unique" UNIQUE("cast_hash")
);
--> statement-breakpoint
CREATE TABLE "analytics_insights_cache" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"insights" text NOT NULL,
	"stats" text NOT NULL,
	"generated_at" timestamp (3) with time zone NOT NULL,
	"expires_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "cast_analytics" (
	"id" text PRIMARY KEY NOT NULL,
	"cast_hash" text NOT NULL,
	"account_id" text NOT NULL,
	"content" text,
	"likes" integer DEFAULT 0 NOT NULL,
	"recasts" integer DEFAULT 0 NOT NULL,
	"replies" integer DEFAULT 0 NOT NULL,
	"published_at" timestamp (3) with time zone NOT NULL,
	"last_updated_at" timestamp (3) with time zone NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "cast_media" (
	"id" text PRIMARY KEY NOT NULL,
	"cast_id" text NOT NULL,
	"url" text NOT NULL,
	"type" text DEFAULT 'image' NOT NULL,
	"order" integer DEFAULT 0 NOT NULL,
	"cloudflare_id" text,
	"livepeer_asset_id" text,
	"livepeer_playback_id" text,
	"video_status" text,
	"mp4_url" text,
	"hls_url" text,
	"thumbnail_url" text,
	"width" integer,
	"height" integer,
	"created_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "cron_runs" (
	"id" text PRIMARY KEY NOT NULL,
	"job_name" text NOT NULL,
	"started_at" timestamp (3) with time zone NOT NULL,
	"finished_at" timestamp (3) with time zone,
	"success" boolean DEFAULT false NOT NULL,
	"published" integer,
	"failed" integer,
	"retrying" integer,
	"skipped" integer,
	"processed" integer,
	"error_message" text,
	"source" text NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "notifications" (
	"id" text PRIMARY KEY NOT NULL,
	"recipient_fid" integer NOT NULL,
	"type" text NOT NULL,
	"cast_hash" text,
	"actor_fid" integer,
	"actor_username" text,
	"actor_display_name" text,
	"actor_pfp_url" text,
	"content" text,
	"read" boolean DEFAULT false NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ops_alerts" (
	"fingerprint" text PRIMARY KEY NOT NULL,
	"last_sent_at" timestamp (3) with time zone NOT NULL,
	"last_payload" text NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "scheduled_casts" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"content" text NOT NULL,
	"scheduled_at" timestamp (3) with time zone NOT NULL,
	"published_at" timestamp (3) with time zone,
	"status" text DEFAULT 'draft' NOT NULL,
	"cast_hash" text,
	"parent_hash" text,
	"channel_id" text,
	"network" text,
	"publish_targets" text,
	"error_message" text,
	"retry_count" integer DEFAULT 0 NOT NULL,
	"thread_id" text,
	"thread_order" integer,
	"created_by_id" text,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "templates" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"name" text NOT NULL,
	"content" text NOT NULL,
	"channel_id" text,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "threads" (
	"id" text PRIMARY KEY NOT NULL,
	"account_id" text NOT NULL,
	"title" text,
	"status" text DEFAULT 'draft' NOT NULL,
	"scheduled_at" timestamp (3) with time zone,
	"published_at" timestamp (3) with time zone,
	"error_message" text,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "typefully_connections" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" text NOT NULL,
	"encrypted_api_key" text NOT NULL,
	"api_key_label" text,
	"typefully_user_id" integer,
	"typefully_user_name" text,
	"typefully_user_email" text,
	"last_validated_at" timestamp (3) with time zone,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL,
	CONSTRAINT "typefully_connections_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "typefully_social_sets" (
	"id" text PRIMARY KEY NOT NULL,
	"connection_id" text NOT NULL,
	"social_set_id" integer NOT NULL,
	"username" text NOT NULL,
	"name" text NOT NULL,
	"profile_image_url" text NOT NULL,
	"team_id" text,
	"team_name" text,
	"linked_account_id" text,
	"last_synced_at" timestamp (3) with time zone NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "user_channels" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" text NOT NULL,
	"channel_id" text NOT NULL,
	"channel_name" text NOT NULL,
	"channel_image_url" text,
	"is_favorite" boolean DEFAULT false NOT NULL,
	"is_tab_pinned" boolean DEFAULT false NOT NULL,
	"pinned_order" integer DEFAULT 0 NOT NULL,
	"use_count" integer DEFAULT 0 NOT NULL,
	"last_used_at" timestamp (3) with time zone,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "user_style_profiles" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" text NOT NULL,
	"fid" integer NOT NULL,
	"tone" text DEFAULT 'casual' NOT NULL,
	"avg_length" integer DEFAULT 150 NOT NULL,
	"common_phrases" text,
	"topics" text,
	"emoji_usage" text DEFAULT 'light' NOT NULL,
	"language_preference" text DEFAULT 'en' NOT NULL,
	"sample_casts" text,
	"engagement_insights" text,
	"analyzed_at" timestamp (3) with time zone NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL,
	CONSTRAINT "user_style_profiles_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" text PRIMARY KEY NOT NULL,
	"fid" integer NOT NULL,
	"username" text NOT NULL,
	"display_name" text,
	"pfp_url" text,
	"role" text DEFAULT 'admin' NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL,
	CONSTRAINT "users_fid_unique" UNIQUE("fid")
);
--> statement-breakpoint
ALTER TABLE "account_documents" ADD CONSTRAINT "account_documents_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_documents" ADD CONSTRAINT "account_documents_added_by_id_users_id_fk" FOREIGN KEY ("added_by_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_knowledge_base" ADD CONSTRAINT "account_knowledge_base_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_knowledge_base" ADD CONSTRAINT "account_knowledge_base_updated_by_id_users_id_fk" FOREIGN KEY ("updated_by_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_members" ADD CONSTRAINT "account_members_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_members" ADD CONSTRAINT "account_members_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "account_members" ADD CONSTRAINT "account_members_invited_by_id_users_id_fk" FOREIGN KEY ("invited_by_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_owner_id_users_id_fk" FOREIGN KEY ("owner_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ai_generated_casts" ADD CONSTRAINT "ai_generated_casts_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "analytics_insights_cache" ADD CONSTRAINT "analytics_insights_cache_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cast_analytics" ADD CONSTRAINT "cast_analytics_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cast_media" ADD CONSTRAINT "cast_media_cast_id_scheduled_casts_id_fk" FOREIGN KEY ("cast_id") REFERENCES "public"."scheduled_casts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "scheduled_casts" ADD CONSTRAINT "scheduled_casts_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "scheduled_casts" ADD CONSTRAINT "scheduled_casts_created_by_id_users_id_fk" FOREIGN KEY ("created_by_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "templates" ADD CONSTRAINT "templates_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "threads" ADD CONSTRAINT "threads_account_id_accounts_id_fk" FOREIGN KEY ("account_id") REFERENCES "public"."accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "typefully_connections" ADD CONSTRAINT "typefully_connections_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "typefully_social_sets" ADD CONSTRAINT "typefully_social_sets_connection_id_typefully_connections_id_fk" FOREIGN KEY ("connection_id") REFERENCES "public"."typefully_connections"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "typefully_social_sets" ADD CONSTRAINT "typefully_social_sets_linked_account_id_accounts_id_fk" FOREIGN KEY ("linked_account_id") REFERENCES "public"."accounts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_channels" ADD CONSTRAINT "user_channels_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_style_profiles" ADD CONSTRAINT "user_style_profiles_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "docs_account_idx" ON "account_documents" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "kb_account_idx" ON "account_knowledge_base" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "account_members_account_user_idx" ON "account_members" USING btree ("account_id","user_id");--> statement-breakpoint
CREATE INDEX "account_members_user_idx" ON "account_members" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "accounts_fid_idx" ON "accounts" USING btree ("fid");--> statement-breakpoint
CREATE INDEX "accounts_signer_idx" ON "accounts" USING btree ("signer_uuid");--> statement-breakpoint
CREATE INDEX "accounts_owner_idx" ON "accounts" USING btree ("owner_id");--> statement-breakpoint
CREATE INDEX "ai_casts_user_idx" ON "ai_generated_casts" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "ai_casts_status_idx" ON "ai_generated_casts" USING btree ("status");--> statement-breakpoint
CREATE INDEX "analytics_insights_cache_account_idx" ON "analytics_insights_cache" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "analytics_cast_hash_idx" ON "cast_analytics" USING btree ("cast_hash");--> statement-breakpoint
CREATE INDEX "analytics_account_idx" ON "cast_analytics" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "analytics_published_idx" ON "cast_analytics" USING btree ("published_at");--> statement-breakpoint
CREATE INDEX "media_cast_idx" ON "cast_media" USING btree ("cast_id");--> statement-breakpoint
CREATE INDEX "media_cloudflare_idx" ON "cast_media" USING btree ("cloudflare_id");--> statement-breakpoint
CREATE INDEX "cron_runs_job_name_idx" ON "cron_runs" USING btree ("job_name");--> statement-breakpoint
CREATE INDEX "cron_runs_success_idx" ON "cron_runs" USING btree ("success");--> statement-breakpoint
CREATE INDEX "cron_runs_started_at_idx" ON "cron_runs" USING btree ("started_at");--> statement-breakpoint
CREATE INDEX "cron_runs_latest_success_idx" ON "cron_runs" USING btree ("job_name","success","finished_at" DESC NULLS LAST);--> statement-breakpoint
CREATE INDEX "notifications_recipient_idx" ON "notifications" USING btree ("recipient_fid");--> statement-breakpoint
CREATE INDEX "notifications_created_idx" ON "notifications" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "notifications_read_idx" ON "notifications" USING btree ("read");--> statement-breakpoint
CREATE INDEX "ops_alerts_last_sent_at_idx" ON "ops_alerts" USING btree ("last_sent_at");--> statement-breakpoint
CREATE INDEX "casts_account_idx" ON "scheduled_casts" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "casts_status_idx" ON "scheduled_casts" USING btree ("status");--> statement-breakpoint
CREATE INDEX "casts_scheduled_idx" ON "scheduled_casts" USING btree ("scheduled_at");--> statement-breakpoint
CREATE INDEX "casts_thread_idx" ON "scheduled_casts" USING btree ("thread_id");--> statement-breakpoint
CREATE INDEX "casts_created_by_idx" ON "scheduled_casts" USING btree ("created_by_id");--> statement-breakpoint
CREATE INDEX "templates_account_idx" ON "templates" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "threads_account_idx" ON "threads" USING btree ("account_id");--> statement-breakpoint
CREATE INDEX "threads_status_idx" ON "threads" USING btree ("status");--> statement-breakpoint
CREATE INDEX "typefully_connections_user_idx" ON "typefully_connections" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "typefully_social_sets_connection_idx" ON "typefully_social_sets" USING btree ("connection_id");--> statement-breakpoint
CREATE INDEX "typefully_social_sets_social_set_idx" ON "typefully_social_sets" USING btree ("social_set_id");--> statement-breakpoint
CREATE INDEX "typefully_social_sets_linked_account_idx" ON "typefully_social_sets" USING btree ("linked_account_id");--> statement-breakpoint
CREATE UNIQUE INDEX "typefully_social_sets_connection_social_set_unique" ON "typefully_social_sets" USING btree ("connection_id","social_set_id");--> statement-breakpoint
CREATE INDEX "user_channels_user_idx" ON "user_channels" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "user_channels_channel_idx" ON "user_channels" USING btree ("channel_id");--> statement-breakpoint
CREATE UNIQUE INDEX "user_channels_unique" ON "user_channels" USING btree ("user_id","channel_id");--> statement-breakpoint
CREATE INDEX "style_profiles_user_idx" ON "user_style_profiles" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "style_profiles_fid_idx" ON "user_style_profiles" USING btree ("fid");--> statement-breakpoint
CREATE INDEX "users_fid_idx" ON "users" USING btree ("fid");