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

ActiveRecord::Schema[8.1].define(version: 2026_12_18_000001) do
  create_table "audit_events", force: :cascade do |t|
    t.integer "purchase_request_id", null: false
    t.integer "actor_id", null: false
    t.string "action", null: false
    t.string "from_status"
    t.string "to_status", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.index ["actor_id"], name: "index_audit_events_on_actor_id"
    t.index ["purchase_request_id", "from_status"], name: "one_decision_per_step", unique: true, where: "from_status IS NOT NULL"
    t.index ["purchase_request_id"], name: "index_audit_events_on_purchase_request_id"
  end

  create_table "purchase_requests", force: :cascade do |t|
    t.integer "requester_id", null: false
    t.string "vendor", null: false
    t.string "description", null: false
    t.text "justification", null: false
    t.integer "amount_cents", null: false
    t.string "status", default: "pending_manager", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["requester_id"], name: "index_purchase_requests_on_requester_id"
    t.index ["status"], name: "index_purchase_requests_on_status"
    t.check_constraint "amount_cents > 0", name: "amount_is_positive"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "audit_events", "purchase_requests"
  add_foreign_key "audit_events", "users", column: "actor_id"
  add_foreign_key "purchase_requests", "users", column: "requester_id"
end
