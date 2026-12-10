class CreateSecretSantas < ActiveRecord::Migration[8.1]
  def change
    create_table :secret_santas do |t|
      t.string :name, null: false
      t.integer :budget, null: false
      t.datetime :drawn_at
      t.timestamps
    end

    create_table :secret_santa_participants do |t|
      t.references :secret_santa, null: false, foreign_key: true
      t.string :name, null: false
      t.string :locale, null: false, default: "en"
      t.string :token, null: false, index: { unique: true }
      # Unique, since each person gets one present
      t.references :recipient, foreign_key: { to_table: :secret_santa_participants, on_delete: :nullify }, index: { unique: true }
      t.timestamps
      # The same as the case-insensitive uniqueness validation, which also compares with lower()
      t.index "secret_santa_id, lower(name)", unique: true, name: "index_secret_santa_participants_on_secret_santa_id_and_name"
    end

    create_table :secret_santa_exclusions do |t|
      t.references :secret_santa, null: false, foreign_key: true
      t.references :participant, null: false, foreign_key: { to_table: :secret_santa_participants, on_delete: :cascade }
      t.references :other_participant, null: false, foreign_key: { to_table: :secret_santa_participants, on_delete: :cascade }
      t.timestamps
      t.index [ :participant_id, :other_participant_id ], unique: true
    end
  end
end
