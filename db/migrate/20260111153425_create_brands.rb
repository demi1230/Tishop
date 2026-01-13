class CreateBrands < ActiveRecord::Migration[8.1]
  def change
    create_table :brands do |t|
      t.string :name
      t.string :website_url

      t.timestamps
    end
    add_index :brands, :name, unique: true
  end
end
