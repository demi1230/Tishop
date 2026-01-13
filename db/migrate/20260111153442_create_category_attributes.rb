class CreateCategoryAttributes < ActiveRecord::Migration[8.1]
  def change
    create_table :category_attributes do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name
      t.string :unit
      t.boolean :is_required

      t.timestamps
    end
  end
end
