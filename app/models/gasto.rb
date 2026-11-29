# Despesa do evento lançada pela organização.
class Gasto < ApplicationRecord
  belongs_to :registrado_por, class_name: "Administrador", optional: true

  before_validation { self.descricao = descricao.to_s.squish }

  validates :descricao, presence: true, length: { maximum: 120 }
  validates :valor, numericality: { greater_than: 0, less_than_or_equal_to: 1_000_000 }
end
