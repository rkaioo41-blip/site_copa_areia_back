# Quais sites (front-end) podem chamar esta API.
# Defina ORIGENS_PERMITIDAS com os endereços separados por vírgula.
origens = ENV.fetch("ORIGENS_PERMITIDAS", "http://localhost:5173").split(",").map(&:strip).reject(&:empty?)

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*origens)
    resource "/api/*",
             headers: :any,
             methods: %i[get post patch delete options],
             max_age: 600
  end
end
