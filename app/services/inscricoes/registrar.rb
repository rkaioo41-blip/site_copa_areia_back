module Inscricoes
  # Registra uma inscrição. Toda a regra de negócio fica aqui, no servidor:
  # prazo, vagas, preço do lote, composição da equipe e atleta repetido.
  #
  # Chamadas simultâneas são colocadas em fila (trava na linha de configuração),
  # então duas inscrições nunca disputam a última vaga ao mesmo tempo.
  class Registrar
    Resultado = Struct.new(:equipe, :criada, keyword_init: true)

    def initialize(pedido:, equipe:, atletas:)
      @pedido = pedido.to_s.strip
      @dados_equipe = equipe.to_h.with_indifferent_access
      @dados_atletas = Array(atletas).map { |atleta| atleta.to_h.with_indifferent_access }
    end

    def executar
      validar_pedido!

      existente = Equipe.find_by(codigo_pedido: @pedido)
      return Resultado.new(equipe: existente, criada: false) if existente

      Equipe.transaction do
        configuracao = Configuracao.atual
        configuracao.lock!

        # Outra requisição do mesmo pedido pode ter terminado enquanto esperávamos a trava.
        existente = Equipe.find_by(codigo_pedido: @pedido)
        next Resultado.new(equipe: existente, criada: false) if existente

        estado = configuracao.estado_das_inscricoes
        recusar_inscricoes_encerradas!(estado) unless estado[:abertas]

        equipe = montar_equipe(configuracao, estado[:lote])
        validar!(equipe)
        verificar_atleta_ja_inscrito!(equipe)
        equipe.save!

        Resultado.new(equipe: equipe, criada: true)
      end
    rescue ActiveRecord::RecordNotUnique => erro
      traduzir_conflito(erro)
    end

    private

    def validar_pedido!
      return if @pedido.match?(/\A[\w-]{8,64}\z/)

      raise Erro.new("Pedido inválido. Atualize a página e tente novamente.", codigo: "pedido_invalido")
    end

    def recusar_inscricoes_encerradas!(estado)
      mensagem = Configuracao::MOTIVOS_DE_ENCERRAMENTO.fetch(estado[:motivo])
      raise Erro.new(mensagem, codigo: estado[:motivo], status: :conflict)
    end

    def montar_equipe(configuracao, lote)
      categoria = @dados_equipe[:categoria].to_s.strip.downcase
      aceitou_termos = booleano(@dados_equipe[:aceitou_termos])

      equipe = Equipe.new(
        codigo_pedido: @pedido,
        lote: lote,
        categoria: categoria,
        nome_equipe: @dados_equipe[:nome_equipe],
        whatsapp: @dados_equipe[:whatsapp],
        forma_pagamento: @dados_equipe[:forma_pagamento],
        # O preço vem SEMPRE do lote no servidor; nada do que o navegador enviar altera o valor.
        valor_total: Equipe::CATEGORIAS.key?(categoria) ? lote.preco_equipe(categoria) : nil,
        aceitou_termos_em: (Time.current if aceitou_termos),
        versao_termos: configuracao.versao_termos,
        declarou_serie_c: booleano(@dados_equipe[:declarou_serie_c]),
        declarou_ciencia_sol: booleano(@dados_equipe[:declarou_ciencia_sol])
      )
      @dados_atletas.each { |dados| equipe.atletas.build(dados.slice(*Atleta::CAMPOS_EDITAVEIS)) }
      equipe
    end

    def validar!(equipe)
      return if equipe.valid?

      mensagens = mensagens_de(equipe)
      raise Erro.new(mensagens.first || "Verifique os dados informados.", codigo: "dados_invalidos", detalhes: mensagens)
    end

    # Mensagens legíveis: erros da equipe + erros de cada atleta ("Atleta 2: Idade ...").
    def mensagens_de(equipe)
      mensagens = []
      equipe.errors.each do |erro|
        next if erro.attribute.to_s.start_with?("atletas")

        mensagens << erro.full_message
      end
      equipe.atletas.each_with_index do |atleta, indice|
        atleta.errors.full_messages.each { |mensagem| mensagens << "Atleta #{indice + 1}: #{mensagem}" }
      end
      mensagens.uniq
    end

    # Atleta já presente em outra inscrição ativa (sem revelar qual equipe).
    def verificar_atleta_ja_inscrito!(equipe)
      nomes = equipe.atletas.map { |atleta| Atleta.normalizar_nome(atleta.nome) }
      conflito = Atleta.joins(:equipe).merge(Equipe.ativas)
                       .where("unaccent(lower(atletas.nome)) IN (?)", nomes)
                       .pick("atletas.nome")
      return if conflito.nil?

      raise Erro.new(
        "O atleta #{conflito} já consta em outra inscrição. Fale com a organização para regularizar.",
        codigo: "atleta_ja_inscrito"
      )
    end

    def traduzir_conflito(erro)
      if erro.message.include?("codigo_pedido")
        existente = Equipe.find_by(codigo_pedido: @pedido)
        return Resultado.new(equipe: existente, criada: false) if existente
      end
      if erro.message.include?("nome_unico_ativo")
        raise Erro.new("Já existe uma equipe inscrita com esse nome nesta categoria.", codigo: "dados_invalidos")
      end
      raise Erro.new("Não foi possível concluir a inscrição. Tente novamente.", codigo: "conflito", status: :conflict)
    end

    def booleano(valor)
      ActiveModel::Type::Boolean.new.cast(valor) == true
    end
  end
end
