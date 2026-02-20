class CreateFeatures < ActiveRecord::Migration[8.1]
  def change
    create_table :features, id: :uuid do |t|
      t.string :key, null: false
      t.boolean :enabled, null: false, default: false
      t.text :description

      t.timestamps
    end

    add_index :features, :key, unique: true
  end
end
