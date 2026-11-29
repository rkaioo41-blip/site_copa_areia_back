module Api
  module V1
    module Administracao
      class AuditoriasController < BaseController
        def index
          registros = Auditoria.includes(:administrador).order(created_at: :desc).limit(200)
          render json: registros.map { |registro|
            {
              id: registro.id,
              administrador: registro.administrador&.nome,
              acao: registro.acao,
              recurso: registro.recurso_tipo && "#{registro.recurso_tipo}##{registro.recurso_id}",
              alteracoes: registro.alteracoes,
              created_at: registro.created_at
            }
          }
        end
      end
    end
  end
end
