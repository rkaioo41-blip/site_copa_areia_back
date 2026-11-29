module Api
  module V1
    module Administracao
      # Lote manual, abertura/fechamento das inscrições e limite de equipes.
      class ConfiguracoesController < BaseController
        def show
          render json: serializar(Configuracao.atual)
        end

        # PATCH /api/v1/administracao/configuracao
        # { lote_manual: 1|2|3|null, inscricoes_abertas: true|false, limite_equipes: 40|null }
        def update
          configuracao = Configuracao.atual
          antes = configuracao.attributes.slice("lote_manual_id", "inscricoes_abertas", "limite_equipes")

          if params.key?(:lote_manual)
            configuracao.lote_manual = params[:lote_manual].blank? ? nil : Lote.find_by!(numero: params[:lote_manual])
          end
          configuracao.inscricoes_abertas = ActiveModel::Type::Boolean.new.cast(params[:inscricoes_abertas]) if params.key?(:inscricoes_abertas)
          configuracao.limite_equipes = params[:limite_equipes].presence if params.key?(:limite_equipes)
          configuracao.save!

          Auditoria.registrar(
            administrador: administrador_atual, acao: "configuracao_alterada", recurso: configuracao,
            alteracoes: { "antes" => antes, "depois" => configuracao.attributes.slice(*antes.keys) }
          )
          render json: serializar(configuracao)
        end

        private

        def serializar(configuracao)
          estado = configuracao.estado_das_inscricoes
          {
            lote_manual: configuracao.lote_manual&.numero,
            inscricoes_abertas: configuracao.inscricoes_abertas,
            limite_equipes: configuracao.limite_equipes,
            versao_termos: configuracao.versao_termos,
            equipes_ativas: Equipe.ativas.count,
            situacao_atual: {
              abertas: estado[:abertas],
              motivo_encerramento: estado[:motivo],
              lote_vigente: estado[:lote] && LoteSerializador.publico(estado[:lote])
            }
          }
        end
      end
    end
  end
end
