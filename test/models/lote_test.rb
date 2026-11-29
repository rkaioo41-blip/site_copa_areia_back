require "test_helper"

class LoteTest < ActiveSupport::TestCase
  setup { @configuracao = criar_lotes_padrao }

  test "o lote vigente muda conforme a data" do
    {
      Date.new(2026, 11, 28) => 1, Date.new(2026, 12, 5) => 1,
      Date.new(2026, 12, 6) => 2, Date.new(2026, 12, 7) => 2,
      Date.new(2026, 12, 8) => 3
    }.each do |data, numero|
      assert_equal numero, @configuracao.lote_vigente(data).numero, "em #{data}"
    end
  end

  test "depois do último lote as inscrições encerram (não volta ao 1º lote)" do
    assert_nil @configuracao.lote_vigente(Date.new(2026, 12, 9))
    estado = @configuracao.estado_das_inscricoes(Date.new(2026, 12, 9))
    assert_not estado[:abertas]
    assert_equal "prazo_encerrado", estado[:motivo]
  end

  test "lote manual da organização vale no lugar da data" do
    @configuracao.update!(lote_manual: Lote.find_by!(numero: 3))
    assert_equal 3, @configuracao.lote_vigente(Date.new(2026, 11, 28)).numero
  end

  test "calcula o preço da equipe e o título" do
    lote = Lote.find_by!(numero: 1)
    assert_equal 90, lote.preco_equipe("dupla")
    assert_equal 135, lote.preco_equipe("trio")
    assert_equal "1º Lote (Até 05/12) — R$ 45,00 por atleta", lote.titulo
  end

  test "rejeita período invertido e preço zero" do
    lote = Lote.new(numero: 9, rotulo: "x", periodo: "x", preco_por_atleta: 0, inicio_em: Date.new(2026, 12, 9), fim_em: Date.new(2026, 12, 1))
    assert_not lote.valid?
    assert lote.errors[:preco_por_atleta].any?
    assert lote.errors[:fim_em].any?
  end
end
