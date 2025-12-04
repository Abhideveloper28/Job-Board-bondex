ENV['DISABLE_BOOTSNAP'] = 'true' if ENV['RAILS_ENV'] == 'test'
require "bootsnap/setup" unless ENV['DISABLE_BOOTSNAP'] == 'true'
ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
