module Api
  module V1
    module Administracao
      class GastosController < BaseController
        def index
          gastos = Gasto.includes(:registrado_por).order(created_at: :desc)
          render json: gastos.map { |gasto| GastoSerializador.completo(gasto) }
        end

        def create
          dados = params.permit(:descricao, :valor).to_h
          gasto = Gasto.create!(dados.merge("registrado_por" => administrador_atual))
          Auditoria.registrar(
            administrador: administrador_atual, acao: "gasto_lancado", recurso: gasto,
            alteracoes: { "descricao" => gasto.descricao, "valor" => gasto.valor.to_f }
          )
          render json: GastoSerializador.completo(gasto), status: :created
        end

        def destroy
          gasto = Gasto.find(params[:id])
          gasto.destroy!
          Auditoria.registrar(
            administrador: administrador_atual, acao: "gasto_excluido", recurso: gasto,
            alteracoes: { "descricao" => gasto.descricao, "valor" => gasto.valor.to_f }
          )
          head :no_content
        end
      end
    end
  end
end
