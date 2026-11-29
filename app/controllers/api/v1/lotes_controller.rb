module Api
  module V1
    # Mostra ao atleta qual lote está valendo e se as inscrições estão abertas.
    class LotesController < ApplicationController
      def atual
        configuracao = Configuracao.atual
        estado = configuracao.estado_das_inscricoes
        lote = estado[:lote]

        render json: {
          inscricoes_abertas: estado[:abertas],
          motivo_encerramento: estado[:motivo],
          mensagem: estado[:motivo] && Configuracao::MOTIVOS_DE_ENCERRAMENTO[estado[:motivo]],
          lote_definido_pela_organizacao: configuracao.lote_manual.present?,
          lote: lote && LoteSerializador.publico(lote),
          categorias: Equipe::CATEGORIAS.map do |valor, dados|
            {
              valor: valor,
              rotulo: dados[:rotulo],
              quantidade: dados[:quantidade],
              composicao: dados[:composicao],
              preco: lote && lote.preco_equipe(valor).to_f
            }
          end
        }
      end
    end
  end
end
