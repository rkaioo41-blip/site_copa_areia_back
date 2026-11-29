require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false

  # HTTPS obrigatório (a hospedagem costuma encerrar o SSL e repassar o cabeçalho).
  config.force_ssl = ENV.fetch("FORCAR_SSL", "true") == "true"
  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/saude" } } }

  config.log_tags = [:request_id]
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  config.i18n.fallbacks = true
  config.active_support.report_deprecations = false
  config.active_record.dump_schema_after_migration = false
end
