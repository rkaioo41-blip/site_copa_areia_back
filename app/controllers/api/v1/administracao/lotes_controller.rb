module Api
  module V1
    module Administracao
      # Preços e datas dos lotes (antes ficavam fixos no código do site).
      class LotesController < BaseController
        def index
          render json: Lote.ordenados.map { |lote| LoteSerializador.completo(lote) }
        end

        def update
          lote = Lote.find(params[:id])
          lote.update!(params.permit(:rotulo, :periodo, :preco_por_atleta, :inicio_em, :fim_em))
          Auditoria.registrar(
            administrador: administrador_atual, acao: "lote_alterado", recurso: lote,
            alteracoes: lote.saved_changes.except("updated_at")
          )
          render json: LoteSerializador.completo(lote)
        end
      end
    end
  end
end
