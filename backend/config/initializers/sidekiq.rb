# config/initializers/sidekiq.rb
redis_url = ENV['REDIS_URL'] || 'redis://localhost:6379/0'

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }

  config.on(:startup) do
    schedule_file = "config/sidekiq_schedule.yml"
    if File.exist?(schedule_file)
      Sidekiq.schedule = YAML.load_file(schedule_file)
      Sidekiq::Scheduler.reload_schedule!
      Rails.logger.info "Loaded Sidekiq schedule from #{schedule_file}"
    else
      Rails.logger.warn "Sidekiq schedule file not found: #{schedule_file}"
    end
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end
