class CreateJobSeekerProfiles < ActiveRecord::Migration[7.2]
  def change
    create_table :job_seeker_profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.boolean :resume
      t.text :bio

      t.timestamps
    end
  end
end
