# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_23_120000) do
  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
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
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "article_tags", force: :cascade do |t|
    t.integer "article_id", null: false
    t.integer "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["article_id", "tag_id"], name: "index_article_tags_on_article_id_and_tag_id", unique: true
    t.index ["article_id"], name: "index_article_tags_on_article_id"
    t.index ["tag_id"], name: "index_article_tags_on_tag_id"
  end

  create_table "articles", force: :cascade do |t|
    t.string "title", null: false
    t.string "slug", null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "featured", default: false, null: false
    t.text "search_text"
    t.index ["published_at"], name: "index_articles_on_published_at"
    t.index ["slug"], name: "index_articles_on_slug", unique: true
  end

  create_table "feed_fetches", force: :cascade do |t|
    t.date "fetched_on", null: false
    t.string "fetcher_hash", null: false
    t.string "reader", null: false
    t.integer "subscribers"
    t.integer "fetches", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fetched_on", "fetcher_hash"], name: "index_feed_fetches_on_fetched_on_and_fetcher_hash", unique: true
  end

  create_table "game_events", force: :cascade do |t|
    t.string "game", null: false
    t.string "level"
    t.string "name", null: false
    t.json "data", default: {}, null: false
    t.string "visitor_hash", null: false
    t.date "occurred_on", null: false
    t.datetime "created_at", null: false
    t.index ["occurred_on"], name: "index_game_events_on_occurred_on"
  end

  create_table "links", force: :cascade do |t|
    t.string "name", null: false
    t.string "url", null: false
    t.string "feed_url"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["url"], name: "index_links_on_url", unique: true
  end

  create_table "page_views", force: :cascade do |t|
    t.string "path", null: false
    t.string "referrer_host"
    t.string "visitor_hash", null: false
    t.date "visited_on", null: false
    t.datetime "created_at", null: false
    t.string "host", null: false
    t.index ["path"], name: "index_page_views_on_path"
    t.index ["visited_on", "visitor_hash"], name: "index_page_views_on_visited_on_and_visitor_hash"
  end

  create_table "secret_santa_exclusions", force: :cascade do |t|
    t.integer "secret_santa_id", null: false
    t.integer "participant_id", null: false
    t.integer "other_participant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["other_participant_id"], name: "index_secret_santa_exclusions_on_other_participant_id"
    t.index ["participant_id", "other_participant_id"], name: "idx_on_participant_id_other_participant_id_dfb6fbb6d1", unique: true
    t.index ["participant_id"], name: "index_secret_santa_exclusions_on_participant_id"
    t.index ["secret_santa_id"], name: "index_secret_santa_exclusions_on_secret_santa_id"
  end

  create_table "secret_santa_participants", force: :cascade do |t|
    t.integer "secret_santa_id", null: false
    t.string "name", null: false
    t.string "locale", default: "en", null: false
    t.string "token", null: false
    t.integer "recipient_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "secret_santa_id, lower(name)", name: "index_secret_santa_participants_on_secret_santa_id_and_name", unique: true
    t.index ["recipient_id"], name: "index_secret_santa_participants_on_recipient_id", unique: true
    t.index ["secret_santa_id"], name: "index_secret_santa_participants_on_secret_santa_id"
    t.index ["token"], name: "index_secret_santa_participants_on_token", unique: true
  end

  create_table "secret_santas", force: :cascade do |t|
    t.string "name", null: false
    t.integer "budget", null: false
    t.datetime "drawn_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "reveal_token", null: false
    t.index ["reveal_token"], name: "index_secret_santas_on_reveal_token", unique: true
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "visitor_salts", force: :cascade do |t|
    t.date "day", null: false
    t.string "value", null: false
    t.index ["day"], name: "index_visitor_salts_on_day", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "article_tags", "articles"
  add_foreign_key "article_tags", "tags"
  add_foreign_key "secret_santa_exclusions", "secret_santa_participants", column: "other_participant_id", on_delete: :cascade
  add_foreign_key "secret_santa_exclusions", "secret_santa_participants", column: "participant_id", on_delete: :cascade
  add_foreign_key "secret_santa_exclusions", "secret_santas"
  add_foreign_key "secret_santa_participants", "secret_santa_participants", column: "recipient_id", on_delete: :nullify
  add_foreign_key "secret_santa_participants", "secret_santas"
end
