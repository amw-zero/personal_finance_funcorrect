if Rails.env.development? || Rails.env.test?
  require 'database_cleaner-active_record'
  DatabaseCleaner.allow_remote_database_url = true
end
