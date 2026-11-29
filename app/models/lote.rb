# Lote de inscrição: preço por atleta e período de validade.
class Lote < ApplicationRecord
  has_many :equipes, dependent: :restrict_with_exception

  # Lotes cujo período inclui a data informada (início vazio = vale desde sempre).
  scope :na_data, lambda { |data|
    where("inicio_em IS NULL OR inicio_em <= ?", data).where("fim_em >= ?", data).order(:numero)
  }
  scope :ordenados, -> { order(:numero) }

  validates :numero, presence: true, uniqueness: true,
                     numericality: { only_integer: true, greater_than: 0 }
  validates :rotulo, :periodo, presence: true
  validates :preco_por_atleta, numericality: { greater_than: 0 }
  validates :fim_em, presence: true
  validate :periodo_coerente

  def self.moeda(valor)
    ActiveSupport::NumberHelper.number_to_currency(valor, unit: "R$ ", separator: ",", delimiter: ".", format: "%u%n")
  end

  # Quanto uma equipe da categoria paga neste lote.
  def preco_equipe(categoria)
    preco_por_atleta * Equipe::CATEGORIAS.fetch(categoria)[:quantidade]
  end

  def titulo
    "#{rotulo} — #{self.class.moeda(preco_por_atleta)} por atleta"
  end

  private

  def periodo_coerente
    return if inicio_em.blank? || fim_em.blank?

    errors.add(:fim_em, "deve ser igual ou posterior à data inicial") if fim_em < inicio_em
  end
end
