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

ActiveRecord::Schema[8.1].define(version: 2026_12_16_121847) do
  create_table "api_tokens", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id"], name: "index_api_tokens_on_shop_id"
    t.index ["token_digest"], name: "index_api_tokens_on_token_digest", unique: true
  end

  create_table "assignments", force: :cascade do |t|
    t.integer "category_id", null: false
    t.integer "barista_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["barista_id"], name: "index_assignments_on_barista_id"
    t.index ["category_id", "barista_id"], name: "index_assignments_on_category_id_and_barista_id", unique: true
    t.index ["category_id"], name: "index_assignments_on_category_id"
  end

  create_table "baristas", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id", "name"], name: "index_baristas_on_shop_id_and_name", unique: true
    t.index ["shop_id"], name: "index_baristas_on_shop_id"
  end

  create_table "categories", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "name", null: false
    t.string "label", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id", "name"], name: "index_categories_on_shop_id_and_name", unique: true
    t.index ["shop_id"], name: "index_categories_on_shop_id"
  end

  create_table "daily_stats", force: :cascade do |t|
    t.integer "category_id", null: false
    t.date "date", null: false
    t.integer "total", default: 0, null: false
    t.integer "cancelled", default: 0, null: false
    t.integer "make_sec", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id", "date"], name: "index_daily_stats_on_category_id_and_date", unique: true
  end

  create_table "memos", force: :cascade do |t|
    t.string "title", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "pinned", default: false, null: false
    t.string "status", default: "waiting", null: false
    t.datetime "done_at"
    t.integer "order_id"
    t.integer "user_id"
    t.index ["order_id"], name: "index_memos_on_order_id"
    t.index ["pinned", "created_at"], name: "index_memos_on_pinned_and_created_at"
    t.index ["user_id"], name: "index_memos_on_user_id"
  end

  create_table "orders", force: :cascade do |t|
    t.integer "external_id", null: false
    t.integer "category_id", null: false
    t.integer "barista_id"
    t.datetime "ordered_at", null: false
    t.integer "wait_sec", default: 0, null: false
    t.integer "make_sec", default: 0, null: false
    t.string "result", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["barista_id"], name: "index_orders_on_barista_id"
    t.index ["category_id", "ordered_at"], name: "index_orders_on_category_id_and_ordered_at"
    t.index ["external_id"], name: "index_orders_on_external_id", unique: true
    t.index ["ordered_at"], name: "index_orders_on_ordered_at"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "key", null: false
    t.string "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id", "key"], name: "index_settings_on_shop_id_and_key", unique: true
  end

  create_table "shops", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_shops_on_code", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "name", null: false
    t.string "role", default: "barista", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["shop_id"], name: "index_users_on_shop_id"
  end

  add_foreign_key "api_tokens", "shops"
  add_foreign_key "assignments", "baristas"
  add_foreign_key "assignments", "categories"
  add_foreign_key "baristas", "shops"
  add_foreign_key "categories", "shops"
  add_foreign_key "daily_stats", "categories"
  add_foreign_key "memos", "orders"
  add_foreign_key "memos", "users"
  add_foreign_key "orders", "baristas"
  add_foreign_key "orders", "categories"
  add_foreign_key "sessions", "users"
  add_foreign_key "settings", "shops"
  add_foreign_key "users", "shops"
end
