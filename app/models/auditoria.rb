# Histórico de ações da organização (quem fez o quê e quando).
class Auditoria < ApplicationRecord
  belongs_to :administrador, optional: true

  def self.registrar(administrador:, acao:, recurso: nil, alteracoes: {})
    create!(
      administrador: administrador,
      acao: acao,
      recurso_tipo: recurso&.class&.name,
      recurso_id: recurso&.id,
      alteracoes: alteracoes
    )
  end
end
