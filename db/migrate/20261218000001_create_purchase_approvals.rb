class CreatePurchaseApprovals < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :role, null: false
      t.timestamps
    end

    create_table :purchase_requests do |t|
      t.references :requester, null: false, foreign_key: { to_table: :users }
      t.string :vendor, null: false
      t.string :description, null: false
      t.text :justification, null: false
      t.integer :amount_cents, null: false # integer cents, never floats
      t.string :status, null: false, default: "pending_manager"
      t.timestamps
      t.index :status
      t.check_constraint "amount_cents > 0", name: "amount_is_positive"
    end

    create_table :audit_events do |t|
      t.references :purchase_request, null: false, foreign_key: true
      t.references :actor, null: false, foreign_key: { to_table: :users }
      t.string :action, null: false
      t.string :from_status
      t.string :to_status, null: false
      t.text :comment
      t.datetime :created_at, null: false # no updated_at: events never change

      # Second line of defence behind the row lock: the database itself refuses
      # to store two decisions for the same step of the same request.
      t.index %i[purchase_request_id from_status], unique: true,
        where: "from_status IS NOT NULL", name: "one_decision_per_step"
    end
  end
end
