module Inscricoes
  # Erro de negócio com mensagem pronta para mostrar ao atleta.
  class Erro < StandardError
    attr_reader :codigo, :status, :detalhes

    def initialize(mensagem, codigo:, status: :unprocessable_entity, detalhes: nil)
      super(mensagem)
      @codigo = codigo
      @status = status
      @detalhes = detalhes
    end
  end
end
