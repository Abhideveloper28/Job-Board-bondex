class CreateApplications < ActiveRecord::Migration[7.0]
  def change
    create_table :applications do |t|
      t.references :job, null: false, foreign_key: true
      t.references :applicant, null: false, foreign_key: { to_table: :users }
      t.text :cover_letter
      t.integer :status, null: false, default: 0  # pending, reviewing, accepted, rejected
      t.datetime :read_at
      t.jsonb :meta, default: {}

      t.timestamps
    end

    add_index :applications, :status
  end
end
