# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2022_10_12_121235) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_admin_comments", force: :cascade do |t|
    t.string "namespace"
    t.text "body"
    t.string "resource_type"
    t.bigint "resource_id"
    t.string "author_type"
    t.bigint "author_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author_type_and_author_id"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource_type_and_resource_id"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.bigint "byte_size", null: false
    t.string "checksum", null: false
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "admin_users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "custom_links", force: :cascade do |t|
    t.string "link"
    t.bigint "project_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_custom_links_on_project_id"
  end

  create_table "integration_logs", force: :cascade do |t|
    t.string "loggable_type"
    t.bigint "loggable_id"
    t.string "request"
    t.string "response"
    t.string "api_name"
    t.string "action"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["loggable_type", "loggable_id"], name: "index_integration_logs_on_loggable_type_and_loggable_id"
  end

  create_table "payments", force: :cascade do |t|
    t.integer "amount"
    t.json "response"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "project_scans", force: :cascade do |t|
    t.bigint "project_id"
    t.integer "current_package", default: 0
    t.float "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_project_scans_on_project_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string "name"
    t.string "video_link"
    t.string "target_id"
    t.string "gif_link"
    t.string "fb_link"
    t.string "insta_link"
    t.string "web_link"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0
    t.integer "orientation"
    t.integer "template"
    t.integer "selected_links"
    t.integer "video_retry_count", default: 0
    t.string "public_video_url"
    t.integer "selected_media"
    t.integer "total_interactions", default: 0
    t.index ["user_id"], name: "index_projects_on_user_id"
  end

  create_table "promotions", force: :cascade do |t|
    t.string "code"
    t.decimal "amount", precision: 64, scale: 12, default: "0.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "free_scans", default: 0
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "user_id"
    t.string "subscription_id"
    t.boolean "active"
    t.float "amount"
    t.string "plan_id"
    t.string "time"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "days_left"
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "transections", force: :cascade do |t|
    t.string "charge_id"
    t.integer "amount_captured"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_transections_on_user_id"
  end

  create_table "user_promotions", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "promotion_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["promotion_id"], name: "index_user_promotions_on_promotion_id"
    t.index ["user_id"], name: "index_user_promotions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_customer_id", limit: 50
    t.integer "balance", default: 0
    t.string "first_name"
    t.string "last_name"
    t.string "industry"
    t.string "country"
    t.string "phone_number"
    t.date "current_period_end"
    t.integer "payment_status"
    t.string "stripe_subscription_id"
    t.boolean "disabled", default: false
    t.string "api_token"
    t.string "api_token_temp"
    t.string "apple_user_id"
    t.string "social_id"
    t.integer "score", default: 0
    t.integer "package"
    t.date "current_period_start"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.string "guest_user_device_id"
    t.boolean "is_account_verified", default: false
    t.string "previous_package"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "webhook_logs", force: :cascade do |t|
    t.string "wehbook_name"
    t.string "params"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "custom_links", "projects"
  add_foreign_key "payments", "users"
  add_foreign_key "transections", "users"
end
