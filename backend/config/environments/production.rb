require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot for better performance and memory savings (ignored by Rake tasks).
  config.eager_load = true

  # Full error reports are disabled.
  config.consider_all_requests_local = false

  # Cache assets for far-future expiry since they are all digest stamped.
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"

  # Store uploaded (encrypted) files on the local file system, in a folder separate from
  # development's so the two environments never delete each other's files (see config/storage.yml).
  config.active_storage.service = :production

  # nginx terminates TLS and proxies to Puma on 127.0.0.1 (see deploy/). RAILS_SSL=false serves
  # plain HTTP instead (the local Docker setup in compose.yaml, reachable only from this machine).
  ssl = ENV.fetch("RAILS_SSL", "true") != "false"
  config.assume_ssl = ssl

  # Force all access to the app over SSL and use secure cookies. nginx sends the
  # Strict-Transport-Security header for every response, so Rails doesn't add its own.
  config.force_ssl = ssl
  config.ssl_options = { hsts: false, redirect: { exclude: ->(request) { request.path.in?(%w[ /up /metrics ]) } } }

  # Log to STDOUT with the current request id as a default log tag.
  config.log_tags = [ :request_id ]
  config.logger   = ActiveSupport::TaggedLogging.logger(STDOUT)

  # Change to "debug" to log everything (including potentially personally-identifiable information!).
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Prevent health checks from clogging up the logs.
  config.silence_healthcheck_path = "/up"

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Replace the default in-process memory cache store with a durable alternative.
  config.cache_store = :solid_cache_store

  # Replace the default in-process and non-durable queuing backend for Active Job.
  config.active_job.queue_adapter = :solid_queue
  config.solid_queue.connects_to = { database: { writing: :queue } }

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Set host to be used by links generated in mailer templates.
  config.action_mailer.default_url_options = { host: "example.com" }

  # Specify outgoing SMTP server. Remember to add smtp/* credentials via bin/rails credentials:edit.
  # config.action_mailer.smtp_settings = {
  #   user_name: Rails.application.credentials.dig(:smtp, :user_name),
  #   password: Rails.application.credentials.dig(:smtp, :password),
  #   address: "smtp.example.com",
  #   port: 587,
  #   authentication: :plain
  # }

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Only use :id for inspections in production.
  config.active_record.attributes_for_inspect = [ :id ]

  # Enable DNS rebinding protection: only accept the host names the app is served on,
  # given as APP_HOSTS (space- or comma-separated, e.g. "namnik.local 192.168.1.48").
  config.hosts = ENV.fetch("APP_HOSTS", "").split(/[\s,]+/).reject(&:empty?)

  # Skip DNS rebinding protection for the health check, and for the metrics endpoint, which a
  # local Prometheus scrapes as http://127.0.0.1:<port>/metrics (nginx doesn't proxy it).
  config.host_authorization = { exclude: ->(request) { request.path.in?(%w[ /up /metrics ]) } }
end
