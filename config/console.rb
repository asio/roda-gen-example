# frozen_string_literal: true

ENV['DATABASE_ROLE'] = 'app'

require_relative '../example'

# Development leaves models, routes and helpers to rack-unreloader, which the REPL does not run
if ENV.fetch('RACK_ENV', 'development') == 'development'
  require_relative '../models'
  DB.sql_log_level = :debug
  DB.loggers << Example.logger
  Dir["#{__dir__}/../routes/*.rb"].each  { |f| require f }
  Dir["#{__dir__}/../helpers/*.rb"].each { |f| require f }
end

puts "Example console — RACK_ENV=#{ENV.fetch('RACK_ENV', 'development')}"
puts 'Available: ' \
     "#{Example} (app class), " \
     "#{ExampleMailer} (mailer), " \
     'DB (Sequel database), models in models/, helpers in helpers/'
