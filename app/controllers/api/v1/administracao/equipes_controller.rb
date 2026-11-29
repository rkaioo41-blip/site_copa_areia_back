module Api
  module V1
    module Administracao
      class EquipesController < BaseController
        # GET /api/v1/administracao/equipes?busca=&categoria=&pagamento=&situacao=
        def index
          equipes = Equipe.includes(:atletas, :lote, :confirmado_por).order(created_at: :desc)

          equipes = case params[:situacao]
                    when "todas" then equipes
                    when "cancelada" then equipes.where(situacao: "cancelada")
                    else equipes.ativas
                    end
          equipes = equipes.where(categoria: params[:categoria]) if Equipe::CATEGORIAS.key?(params[:categoria])
          equipes = equipes.where(status_pagamento: "pago") if params[:pagamento] == "pago"
          equipes = equipes.where(status_pagamento: "pendente") if params[:pagamento] == "pendente"
          equipes = filtrar_por_busca(equipes) if params[:busca].present?

          render json: equipes.map { |equipe| EquipeSerializador.completo(equipe) }
        end

        def show
          render json: EquipeSerializador.completo(buscar_equipe)
        end

        # PATCH /api/v1/administracao/equipes/:id — corrige dados da equipe e/ou dos atletas
        def update
          equipe = buscar_equipe
          equipe.assign_attributes(params.permit(:nome_equipe, :whatsapp, :forma_pagamento))
          atletas_alterados = aplicar_alteracoes_dos_atletas(equipe)

          Equipe.transaction do
            equipe.save!
            atletas_alterados.each(&:save!)
          end

          Auditoria.registrar(
            administrador: administrador_atual, acao: "equipe_editada", recurso: equipe,
            alteracoes: equipe.saved_changes.except("updated_at").merge(
              # Dos atletas guardamos só QUAIS campos mudaram (não os valores): são dados pessoais/saúde.
              "atletas" => atletas_alterados.to_h { |atleta| [atleta.id.to_s, atleta.saved_changes.keys - ["updated_at"]] }
            )
          )
          render json: EquipeSerializador.completo(equipe.reload)
        end

        # PATCH /api/v1/administracao/equipes/:id/pagamento
        # { status_pagamento: "pago" | "pendente" | "reembolsado" }  (ou { pago: true/false })
        def pagamento
          equipe = buscar_equipe
          novo_status = status_solicitado
          return render_erro("Status de pagamento inválido.", :unprocessable_entity, "status_invalido") unless novo_status

          anterior = equipe.status_pagamento
          equipe.registrar_pagamento!(novo_status, administrador_atual)
          Auditoria.registrar(
            administrador: administrador_atual, acao: "pagamento_alterado", recurso: equipe,
            alteracoes: { "status_pagamento" => [anterior, novo_status] }
          )
          render json: EquipeSerializador.completo(equipe)
        end

        # POST /api/v1/administracao/equipes/:id/cancelar
        def cancelar
          equipe = buscar_equipe
          equipe.cancelar!
          Auditoria.registrar(administrador: administrador_atual, acao: "equipe_cancelada", recurso: equipe)
          render json: EquipeSerializador.completo(equipe)
        end

        private

        def buscar_equipe
          Equipe.includes(:atletas, :lote, :confirmado_por).find(params[:id])
        end

        def filtrar_por_busca(equipes)
          termo = "%#{ActiveRecord::Base.sanitize_sql_like(params[:busca].to_s.strip.downcase)}%"
          equipes.where(
            "lower(equipes.nome_equipe) LIKE :termo OR EXISTS " \
            "(SELECT 1 FROM atletas WHERE atletas.equipe_id = equipes.id AND lower(atletas.nome) LIKE :termo)",
            termo: termo
          )
        end

        def status_solicitado
          if params.key?(:status_pagamento)
            params[:status_pagamento].to_s.presence_in(Equipe::STATUS_DE_PAGAMENTO)
          elsif params.key?(:pago)
            ActiveModel::Type::Boolean.new.cast(params[:pago]) ? "pago" : "pendente"
          end
        end

        # Aplica na memória as correções de atletas ({ atletas: [{ id:, nome:, ... }] }).
        def aplicar_alteracoes_dos_atletas(equipe)
          lista = params[:atletas]
          return [] unless lista.is_a?(Array)

          lista.filter_map do |dados|
            next unless dados.respond_to?(:permit)

            atleta = equipe.atletas.detect { |a| a.id == dados[:id].to_i }
            next unless atleta

            atleta.assign_attributes(dados.permit(*Atleta::CAMPOS_EDITAVEIS))
            atleta if atleta.changed?
          end
        end
      end
    end
  end
end
