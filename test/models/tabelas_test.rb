require "test_helper"

# O Rails usa regras de plural do inglês (ex.: "atleta" ficaria "atleta").
# Este teste garante que cada model encontra a sua tabela em português.
class TabelasTest < ActiveSupport::TestCase
  ESPERADAS = {
    Lote => "lotes", Configuracao => "configuracoes", Administrador => "administradores",
    Sessao => "sessoes", Equipe => "equipes", Atleta => "atletas", Gasto => "gastos", Auditoria => "auditorias"
  }.freeze

  test "cada model aponta para a tabela certa" do
    ESPERADAS.each do |modelo, tabela|
      assert_equal tabela, modelo.table_name, modelo.name
      assert modelo.table_exists?, "tabela #{tabela} não existe"
    end
  end
end
