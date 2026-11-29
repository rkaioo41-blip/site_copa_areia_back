# Jogador de uma equipe, com a ficha de saúde.
class Atleta < ApplicationRecord
  OPCOES_RESPIRATORIO = ["Não", "Sim (Asma / Bronquite / Rinite)"].freeze
  CAMPOS_EDITAVEIS = %i[nome idade altura_cm peso_kg problema_respiratorio contato_emergencia].freeze

  belongs_to :equipe, inverse_of: :atletas

  before_validation :normalizar_campos

  validates :numero, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 3 }
  validates :nome, presence: true, length: { in: 5..80 }
  validate :nome_e_sobrenome
  validates :sexo, inclusion: { in: %w[Masculino Feminino] }
  validates :idade, numericality: { only_integer: true, greater_than_or_equal_to: 10, less_than_or_equal_to: 99 }
  validates :altura_cm, numericality: { only_integer: true, greater_than_or_equal_to: 100, less_than_or_equal_to: 250 }
  validates :peso_kg, numericality: { greater_than_or_equal_to: 25, less_than_or_equal_to: 250 }
  validates :problema_respiratorio, inclusion: { in: OPCOES_RESPIRATORIO }
  validates :contato_emergencia, presence: true, length: { in: 5..120 }

  # Compara nomes sem acento e sem diferença de maiúsculas ("João" = "joao").
  def self.normalizar_nome(nome)
    I18n.transliterate(nome.to_s).downcase.squish
  end

  def alerta_respiratorio?
    problema_respiratorio != "Não"
  end

  private

  def normalizar_campos
    self.nome = nome.to_s.squish
    self.contato_emergencia = contato_emergencia.to_s.squish
  end

  def nome_e_sobrenome
    return if nome.blank? || nome.split.size >= 2

    errors.add(:nome, "deve ter nome e sobrenome")
  end
end
