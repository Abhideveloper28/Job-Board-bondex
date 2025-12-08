# spec/rails_helper.rb
ENV["RAILS_ENV"] ||= "test"
require File.expand_path("../config/environment", __dir__)
require "pundit/rspec"


abort("The Rails environment is running in production mode!") if Rails.env.production?

require "rspec/rails"
require "devise"

# Checks for pending migrations before tests run.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  puts e.to_s.strip
  exit 1
end
Dir[Rails.root.join("spec/support/**/*.rb")].sort.each { |f| require f }

RSpec.configure do |config|
   config.include AuthHelpers
  #
  # FactoryBot shortcuts: create(:user)
  #
  config.include FactoryBot::Syntax::Methods

  #
  # Devise login helpers for request specs
  #
  config.include Devise::Test::IntegrationHelpers, type: :request

  #
  # Infer spec types automatically from folder structure:
  # spec/models → model tests
  # spec/requests → request tests
  #
  config.infer_spec_type_from_file_location!

  #
  # Rails-related lines
  #
  config.use_transactional_fixtures = true
  config.filter_rails_from_backtrace!
end
