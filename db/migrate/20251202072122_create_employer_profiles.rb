class CreateEmployerProfiles < ActiveRecord::Migration[7.2]
  def change
    create_table :employer_profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :company_name
      t.string :website
      t.string :location
      t.text :description

      t.timestamps
    end
  end
end
