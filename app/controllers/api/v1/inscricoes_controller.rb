module Api
  module V1
    class InscricoesController < ApplicationController
      # POST /api/v1/inscricoes
      # { pedido, equipe: {...}, atletas: [{...}, ...] }
      def create
        resultado = Inscricoes::Registrar.new(
          pedido: params[:pedido],
          equipe: dados_da_equipe,
          atletas: dados_dos_atletas
        ).executar

        render json: EquipeSerializador.comprovante(resultado.equipe),
               status: resultado.criada ? :created : :ok
      end

      # GET /api/v1/inscricoes/:protocolo — o atleta consulta a situação da inscrição
      def show
        equipe = Equipe.includes(:lote).find_by!(protocolo: params[:protocolo].to_s.strip.upcase)
        render json: EquipeSerializador.consulta(equipe)
      end

      private

      def dados_da_equipe
        params.require(:equipe).permit(
          :categoria, :nome_equipe, :whatsapp, :forma_pagamento,
          :aceitou_termos, :declarou_serie_c, :declarou_ciencia_sol
        )
      end

      def dados_dos_atletas
        lista = params.require(:atletas)
        raise ActionController::BadRequest, "O campo atletas deve ser uma lista." unless lista.is_a?(Array)

        lista.map do |atleta|
          raise ActionController::BadRequest, "Cada atleta deve ser um objeto." unless atleta.respond_to?(:permit)

          atleta.permit(*Atleta::CAMPOS_EDITAVEIS)
        end
      end
    end
  end
end
