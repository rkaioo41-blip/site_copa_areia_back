require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  setup do
    criar_lotes_padrao
    travel_to HOJE
    @admin = criar_administrador
  end

  teardown { travel_back }

  def json = JSON.parse(response.body)

  def entrar
    post "/api/v1/sessao", params: { email: "org@exemplo.com", senha: "uma-senha-bem-longa" }, as: :json
    json["token"]
  end

  def autorizado(token) = { "Authorization" => "Bearer #{token}" }

  test "saúde" do
    get "/saude"
    assert_response :success
    assert_equal "ok", json["status"]
  end

  test "lote atual mostra preço e categorias" do
    get "/api/v1/lote_atual"
    assert_response :success
    assert_equal true, json["inscricoes_abertas"]
    assert_equal 1, json.dig("lote", "numero")
    assert_equal 90.0, json["categorias"].find { |c| c["valor"] == "dupla" }["preco"]
  end

  test "lote atual avisa quando encerrou" do
    travel_to Time.zone.local(2026, 12, 9)
    get "/api/v1/lote_atual"
    assert_equal false, json["inscricoes_abertas"]
    assert_equal "prazo_encerrado", json["motivo_encerramento"]
    assert_nil json["lote"]
  end

  test "inscrição devolve o comprovante e é idempotente" do
    corpo = dados_de_dupla
    post "/api/v1/inscricoes", params: corpo, as: :json
    assert_response :created
    protocolo = json["protocolo"]
    assert_equal 90.0, json["valor_total"]
    assert_equal "1º Lote (Até 05/12)", json["lote_label"]
    assert_equal 2, json["atletas"].size
    assert_not json["atletas"].first.key?("contato_emergencia")

    post "/api/v1/inscricoes", params: corpo, as: :json
    assert_response :ok
    assert_equal protocolo, json["protocolo"]

    get "/api/v1/inscricoes/#{protocolo.downcase}"
    assert_response :success
    assert_equal "pendente", json["status_pagamento"]
    assert_not json.key?("atletas")
    assert_not json.key?("whatsapp")
  end

  test "inscrição inválida retorna 422 com mensagem" do
    post "/api/v1/inscricoes", params: dados_de_dupla(nome_equipe: ""), as: :json
    assert_response :unprocessable_entity
    assert_equal "dados_invalidos", json["codigo"]
    assert_match(/Nome da equipe/, json["erro"])
  end

  test "inscrição fora do prazo retorna 409" do
    travel_to Time.zone.local(2026, 12, 9)
    post "/api/v1/inscricoes", params: dados_de_dupla, as: :json
    assert_response :conflict
    assert_equal "prazo_encerrado", json["codigo"]
  end

  test "corpo sem atletas retorna 400" do
    post "/api/v1/inscricoes", params: dados_de_dupla.except(:atletas), as: :json
    assert_response :bad_request
  end

  test "protocolo inexistente retorna 404" do
    get "/api/v1/inscricoes/CA-NAOEXISTE"
    assert_response :not_found
  end

  test "área da organização exige login" do
    %w[equipes gastos resumo configuracao lotes auditorias].each do |recurso|
      get "/api/v1/administracao/#{recurso}"
      assert_response :unauthorized, recurso
    end
    get "/api/v1/administracao/equipes", headers: autorizado("token-falso")
    assert_response :unauthorized
  end

  test "login com senha errada falha" do
    post "/api/v1/sessao", params: { email: "org@exemplo.com", senha: "errada" }, as: :json
    assert_response :unauthorized
    assert_equal "credenciais_invalidas", json["codigo"]
    post "/api/v1/sessao", params: { email: "ninguem@exemplo.com", senha: "qualquer" }, as: :json
    assert_response :unauthorized
  end

  test "fluxo completo da organização" do
    post "/api/v1/inscricoes", params: dados_de_dupla, as: :json
    equipe_id = Equipe.last.id
    token = entrar
    cab = autorizado(token)

    get "/api/v1/administracao/equipes", headers: cab
    assert_response :success
    assert_equal 1, json.size
    assert_equal "João Silva", json.first["atletas"].first["nome"]
    assert_equal false, json.first["pago"]

    get "/api/v1/administracao/equipes", params: { pagamento: "pago" }, headers: cab
    assert_equal 0, json.size
    get "/api/v1/administracao/equipes", params: { busca: "pedro" }, headers: cab
    assert_equal 1, json.size

    patch "/api/v1/administracao/equipes/#{equipe_id}/pagamento", params: { status_pagamento: "pago" }, headers: cab, as: :json
    assert_response :success
    assert_equal true, json["pago"]
    assert_equal "Organização", json["confirmado_por"]

    patch "/api/v1/administracao/equipes/#{equipe_id}/pagamento", params: { status_pagamento: "invalido" }, headers: cab, as: :json
    assert_response :unprocessable_entity

    post "/api/v1/administracao/gastos", params: { descricao: "Gelo e água", valor: 30.5 }, headers: cab, as: :json
    assert_response :created
    gasto_id = json["id"]
    post "/api/v1/administracao/gastos", params: { descricao: "Zero", valor: 0 }, headers: cab, as: :json
    assert_response :unprocessable_entity

    get "/api/v1/administracao/resumo", headers: cab
    assert_equal 90.0, json.dig("financeiro", "arrecadado")
    assert_equal 30.5, json.dig("financeiro", "total_gastos")
    assert_equal 59.5, json.dig("financeiro", "saldo_liquido")
    assert_equal 1, json.dig("equipes", "pagas")
    assert_equal 2, json.dig("atletas", "total")

    delete "/api/v1/administracao/gastos/#{gasto_id}", headers: cab
    assert_response :no_content

    patch "/api/v1/administracao/configuracao", params: { lote_manual: 2, limite_equipes: 10 }, headers: cab, as: :json
    assert_response :success
    assert_equal 2, json["lote_manual"]
    assert_equal 2, json.dig("situacao_atual", "lote_vigente", "numero")
    patch "/api/v1/administracao/configuracao", params: { lote_manual: nil }, headers: cab, as: :json
    assert_nil json["lote_manual"]

    patch "/api/v1/administracao/lotes/#{Lote.first.id}", params: { preco_por_atleta: 55 }, headers: cab, as: :json
    assert_response :success
    assert_equal 55.0, json["preco_por_atleta"]

    patch "/api/v1/administracao/equipes/#{equipe_id}", params: { nome_equipe: "Areia Forte", atletas: [{ id: Equipe.last.atletas.first.id, idade: 30 }] }, headers: cab, as: :json
    assert_response :success
    assert_equal "Areia Forte", json["nome_equipe"]
    assert_equal 30, json["atletas"].first["idade"]

    post "/api/v1/administracao/equipes/#{equipe_id}/cancelar", headers: cab
    assert_response :success
    assert_equal "cancelada", json["situacao"]
    get "/api/v1/administracao/equipes", headers: cab
    assert_equal 0, json.size

    get "/api/v1/administracao/auditorias", headers: cab
    acoes = json.map { |a| a["acao"] }
    assert_includes acoes, "pagamento_alterado"
    assert_includes acoes, "equipe_cancelada"
    # dados pessoais dos atletas não vão para a auditoria
    assert_not_includes json.to_s, "Silva"

    delete "/api/v1/sessao", headers: cab
    assert_response :no_content
    get "/api/v1/administracao/equipes", headers: cab
    assert_response :unauthorized
  end

  test "sessão expirada deixa de valer" do
    token = entrar
    travel 13.hours
    get "/api/v1/administracao/equipes", headers: autorizado(token)
    assert_response :unauthorized
  end

  test "administrador desativado perde o acesso" do
    token = entrar
    @admin.update!(ativo: false)
    get "/api/v1/administracao/equipes", headers: autorizado(token)
    assert_response :unauthorized
  end
end
