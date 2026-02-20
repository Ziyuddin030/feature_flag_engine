class CreateFeatureOverrides < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_overrides, id: :uuid do |t|
      t.references :feature, type: :uuid, null: false, foreign_key: true
      t.string :level, null: false
      t.string :subject_id, null: false
      t.boolean :enabled, null: false

      t.timestamps
    end

    add_index :feature_overrides,
              [ :feature_id, :level, :subject_id ],
              unique: true,
              name: "index_feature_override_uniqueness"
  end
end
