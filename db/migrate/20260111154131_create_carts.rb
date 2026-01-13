class CreateCarts < ActiveRecord::Migration[8.1]
  def change
    create_table :carts do |t|
      t.references :user, null: true, foreign_key: true
      t.string :session_id
      t.string :status, null: false, default: 'active'

      t.timestamps
    end
    add_index :carts, :session_id
  end
end
