class CreateJobs < ActiveRecord::Migration[7.0]
  def change
    create_table :jobs do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description, null: false
      t.string :location
      t.string :category
      t.integer :salary_min
      t.integer :salary_max
      t.integer :status, null: false, default: 0   # draft, published, filled, expired
      t.references :employer, null: false, foreign_key: { to_table: :users }
      t.datetime :expires_at
      t.datetime :filled_at
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :jobs, :slug, unique: true
    add_index :jobs, :status
    add_index :jobs, :location
    add_index :jobs, :category
    add_index :jobs, :deleted_at
  end
end
