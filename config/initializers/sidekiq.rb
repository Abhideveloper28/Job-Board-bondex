require "sidekiq/cron/job"

Sidekiq::Cron::Job.load_from_hash YAML.load_file(Rails.root.join("config/sidekiq.yml"))[:schedule]
