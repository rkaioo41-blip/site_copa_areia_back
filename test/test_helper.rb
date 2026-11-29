ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  # Hoje "fictício" dentro do período do 1º lote
  HOJE = Time.zone.local(2026, 11, 28, 12, 0, 0)

  def criar_lotes_padrao
    Lote.create!(numero: 1, rotulo: "1º Lote (Até 05/12)", periodo: "Até 05/12", preco_por_atleta: 45, fim_em: Date.new(2026, 12, 5))
    Lote.create!(numero: 2, rotulo: "2º Lote (06 e 07/12)", periodo: "06 e 07/12", preco_por_atleta: 50,
                 inicio_em: Date.new(2026, 12, 6), fim_em: Date.new(2026, 12, 7))
    Lote.create!(numero: 3, rotulo: "3º Lote (Dia 08/12)", periodo: "Dia 08/12", preco_por_atleta: 60,
                 inicio_em: Date.new(2026, 12, 8), fim_em: Date.new(2026, 12, 8))
    Configuracao.atual
  end

  def atleta_valido(nome, extra = {})
    { nome: nome, idade: 28, altura_cm: 175, peso_kg: 75.5, problema_respiratorio: "Não", contato_emergencia: "Mãe (62) 99999-0000" }.merge(extra)
  end

  # Dados de uma inscrição de dupla válida (o formato que o front envia).
  def dados_de_dupla(nome_equipe: "Areia Brava", atletas: nil, **equipe_extra)
    {
      pedido: SecureRandom.uuid,
      equipe: {
        categoria: "dupla", nome_equipe: nome_equipe, whatsapp: "(62) 99999-9999",
        forma_pagamento: "PIX", aceitou_termos: true, declarou_serie_c: true, declarou_ciencia_sol: true
      }.merge(equipe_extra),
      atletas: atletas || [atleta_valido("João Silva"), atleta_valido("Pedro Souza")]
    }
  end

  def registrar(dados)
    Inscricoes::Registrar.new(**dados).executar
  end

  def criar_administrador(email: "org@exemplo.com", senha: "uma-senha-bem-longa")
    Administrador.create!(nome: "Organização", email: email, password: senha)
  end
end
