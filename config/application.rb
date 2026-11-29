require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module CopaAreia
  class Application < Rails::Application
    config.load_defaults 8.0

    # API pura: sem views, cookies de sessão ou middleware de navegador.
    config.api_only = true

    config.time_zone = "America/Sao_Paulo"
    config.i18n.default_locale = :"pt-BR"
  end
end
