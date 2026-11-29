require "test_helper"

class RegistrarTest < ActiveSupport::TestCase
  setup do
    criar_lotes_padrao
    travel_to HOJE
  end

  teardown { travel_back }

  test "cria a inscrição com o preço do lote vigente" do
    resultado = registrar(dados_de_dupla)
    assert resultado.criada
    assert_equal 90, resultado.equipe.valor_total
    assert_equal "1º Lote (Até 05/12)", resultado.equipe.lote_label
    assert_equal 2, resultado.equipe.atletas.count
    assert_equal "pendente", resultado.equipe.status_pagamento
  end

  test "o preço acompanha o lote da data" do
    travel_to Time.zone.local(2026, 12, 6, 10)
    assert_equal 100, registrar(dados_de_dupla).equipe.valor_total
    travel_to Time.zone.local(2026, 12, 8, 10)
    assert_equal 120, registrar(dados_de_dupla(nome_equipe: "Outra Equipe", atletas: [atleta_valido("Carlos Dias"), atleta_valido("Bruno Alves")])).equipe.valor_total
  end

  test "mesmo pedido enviado duas vezes não duplica a inscrição" do
    dados = dados_de_dupla
    primeira = registrar(dados)
    segunda = registrar(dados)
    assert primeira.criada
    assert_not segunda.criada
    assert_equal primeira.equipe.id, segunda.equipe.id
    assert_equal 1, Equipe.count
  end

  test "recusa inscrição depois do prazo" do
    travel_to Time.zone.local(2026, 12, 9, 10)
    erro = assert_raises(Inscricoes::Erro) { registrar(dados_de_dupla) }
    assert_equal "prazo_encerrado", erro.codigo
    assert_equal :conflict, erro.status
    assert_equal 0, Equipe.count
  end

  test "recusa quando a organização fecha as inscrições" do
    Configuracao.atual.update!(inscricoes_abertas: false)
    erro = assert_raises(Inscricoes::Erro) { registrar(dados_de_dupla) }
    assert_equal "fechadas_pela_organizacao", erro.codigo
  end

  test "respeita o limite de equipes" do
    Configuracao.atual.update!(limite_equipes: 1)
    registrar(dados_de_dupla)
    erro = assert_raises(Inscricoes::Erro) do
      registrar(dados_de_dupla(nome_equipe: "Segunda", atletas: [atleta_valido("Carlos Dias"), atleta_valido("Bruno Alves")]))
    end
    assert_equal "vagas_esgotadas", erro.codigo
  end

  test "recusa atleta que já está em outra equipe, mesmo com acento diferente" do
    registrar(dados_de_dupla)
    erro = assert_raises(Inscricoes::Erro) do
      registrar(dados_de_dupla(nome_equipe: "Segunda", atletas: [atleta_valido("JOAO SILVA"), atleta_valido("Bruno Alves")]))
    end
    assert_equal "atleta_ja_inscrito", erro.codigo
    assert_not_includes erro.message, "Areia Brava" # não revela a outra equipe
  end

  test "atleta de equipe cancelada pode se inscrever de novo" do
    registrar(dados_de_dupla).equipe.cancelar!
    assert registrar(dados_de_dupla(nome_equipe: "Nova Equipe")).criada
  end

  test "devolve mensagens claras por atleta" do
    dados = dados_de_dupla(atletas: [atleta_valido("João Silva"), atleta_valido("Pedro Souza", idade: 5)])
    erro = assert_raises(Inscricoes::Erro) { registrar(dados) }
    assert_equal "dados_invalidos", erro.codigo
    assert_includes erro.detalhes.join(" "), "Atleta 2: Idade deve ser maior ou igual a 10"
  end

  test "sem aceitar os termos a inscrição não é salva" do
    erro = assert_raises(Inscricoes::Erro) { registrar(dados_de_dupla(aceitou_termos: false)) }
    assert_includes erro.detalhes.join(" "), "termos"
    assert_equal 0, Equipe.count
  end

  test "ignora preço, status e sexo enviados pelo navegador" do
    dados = dados_de_dupla(valor_total: 1, status_pagamento: "pago", pago: true)
    dados[:atletas] = dados[:atletas].map { |a| a.merge(sexo: "Feminino") }
    equipe = registrar(dados).equipe
    assert_equal 90, equipe.valor_total
    assert_equal "pendente", equipe.status_pagamento
    assert_equal %w[Masculino Masculino], equipe.atletas.map(&:sexo)
  end

  test "pedido malformado é recusado" do
    dados = dados_de_dupla.merge(pedido: "x")
    assert_equal "pedido_invalido", assert_raises(Inscricoes::Erro) { registrar(dados) }.codigo
  end

  test "trio misto cria 3 atletas com a terceira feminina" do
    dados = dados_de_dupla(categoria: "trio", atletas: [atleta_valido("João Silva"), atleta_valido("Pedro Souza"), atleta_valido("Maria Lima")])
    equipe = registrar(dados).equipe
    assert_equal 135, equipe.valor_total
    assert_equal "Feminino", equipe.atletas.last.sexo
  end
end
