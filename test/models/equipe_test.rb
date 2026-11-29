require "test_helper"

class EquipeTest < ActiveSupport::TestCase
  setup do
    criar_lotes_padrao
    @lote = Lote.find_by!(numero: 1)
  end

  def nova_equipe(categoria: "dupla", nome: "Areia Brava", atletas: 2)
    equipe = Equipe.new(
      codigo_pedido: SecureRandom.uuid, lote: @lote, categoria: categoria, nome_equipe: nome,
      whatsapp: "(62) 99999-9999", forma_pagamento: "PIX", valor_total: 90,
      aceitou_termos_em: Time.current, versao_termos: "2026-1", declarou_serie_c: true, declarou_ciencia_sol: true
    )
    nomes = ["João Silva", "Pedro Souza", "Maria Lima"]
    atletas.times { |i| equipe.atletas.build(atleta_valido(nomes[i])) }
    equipe
  end

  test "gera protocolo, numera atletas e define o sexo no servidor" do
    equipe = nova_equipe(categoria: "trio", atletas: 3)
    equipe.save!
    assert_match(/\ACA-[A-Z2-9]{8}\z/, equipe.protocolo)
    assert_equal [1, 2, 3], equipe.atletas.map(&:numero)
    assert_equal %w[Masculino Masculino Feminino], equipe.atletas.map(&:sexo)
  end

  test "dupla é sempre masculina" do
    equipe = nova_equipe.tap(&:save!)
    assert_equal %w[Masculino Masculino], equipe.atletas.map(&:sexo)
  end

  test "exige a quantidade certa de atletas" do
    equipe = nova_equipe(atletas: 1)
    assert_not equipe.valid?
    assert_includes equipe.errors.full_messages.join(" "), "exige 2 atletas"
  end

  test "não aceita nome de equipe repetido na categoria (ignora maiúsculas)" do
    nova_equipe.save!
    repetida = nova_equipe(nome: "AREIA brava")
    repetida.atletas.each_with_index { |a, i| a.nome = "Outro Nome #{%w[Um Dois][i]}" }
    assert_not repetida.valid?
    assert repetida.errors[:nome_equipe].any?
  end

  test "equipe cancelada libera o nome" do
    nova_equipe.tap(&:save!).cancelar!
    outra = nova_equipe
    assert outra.valid?, outra.errors.full_messages.to_s
  end

  test "valida o WhatsApp" do
    equipe = nova_equipe
    equipe.whatsapp = "123"
    assert_not equipe.valid?
    assert equipe.errors[:whatsapp].any?
  end

  test "exige as declarações e o aceite dos termos na criação" do
    equipe = nova_equipe
    equipe.aceitou_termos_em = nil
    equipe.declarou_serie_c = false
    assert_not equipe.valid?
    assert_equal 2, equipe.errors[:base].size
  end

  test "registrar pagamento guarda data e quem confirmou" do
    equipe = nova_equipe.tap(&:save!)
    admin = criar_administrador
    equipe.registrar_pagamento!("pago", admin)
    assert equipe.pago?
    assert_not_nil equipe.pago_em
    assert_equal admin, equipe.confirmado_por
    equipe.registrar_pagamento!("pendente", admin)
    assert_nil equipe.pago_em
  end

  test "o banco recusa equipe paga sem data de pagamento (última linha de defesa)" do
    equipe = nova_equipe.tap(&:save!)
    assert_raises(ActiveRecord::StatementInvalid) do
      equipe.update_columns(status_pagamento: "pago", pago_em: nil)
    end
  end
end
