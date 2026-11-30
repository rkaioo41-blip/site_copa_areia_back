# Limites de requisições (proteção contra tentativa de adivinhar senha e spam).
# O Rack::Attack entra no Rails sozinho pelo Railtie; aqui só configuramos as regras.
# Atenção: o contador fica na memória de cada processo. Com vários servidores,
# troque por um cache compartilhado (Redis, por exemplo).
class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  def self.ip_do(req)
    req.env["action_dispatch.remote_ip"]&.to_s || req.ip
  end

  # Login: 5 tentativas por minuto por IP
  throttle("login/ip", limit: 5, period: 60) do |req|
    ip_do(req) if req.post? && req.path == "/api/v1/sessao"
  end

  # Inscrição: 30 por 10 minutos por IP (muitos atletas podem dividir o mesmo Wi-Fi)
  throttle("inscricao/ip", limit: 30, period: 600) do |req|
    ip_do(req) if req.post? && req.path == "/api/v1/inscricoes"
  end

  # Consulta por protocolo: 30 por minuto por IP
  throttle("consulta/ip", limit: 30, period: 60) do |req|
    ip_do(req) if req.get? && req.path.start_with?("/api/v1/inscricoes/")
  end

  throttle("inscritos/ip", limit: 60, period: 60) do |req|
    ip_do(req) if req.get? && req.path == "/api/v1/inscritos"
  end

  self.throttled_responder = lambda do |req|
    tempo = (req.env["rack.attack.match_data"] || {})[:period].to_i
    corpo = { erro: "Muitas tentativas. Aguarde um pouco e tente de novo.", codigo: "muitas_requisicoes" }.to_json
    [429, { "Content-Type" => "application/json", "Retry-After" => tempo.to_s }, [corpo]]
  end
end
