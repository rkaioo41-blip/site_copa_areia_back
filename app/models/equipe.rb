# Uma dupla ou trio inscrito no campeonato.
class Equipe < ApplicationRecord
  CATEGORIAS = {
    "dupla" => { rotulo: "Dupla Masculina – Série C", quantidade: 2, composicao: "2 Homens" },
    "trio" => { rotulo: "Trio Misto – Série C", quantidade: 3, composicao: "2 Homens e 1 Mulher" }
  }.freeze
  FORMAS_DE_PAGAMENTO = ["PIX", "Cartão (Link de Pagamento)"].freeze
  STATUS_DE_PAGAMENTO = %w[pendente pago reembolsado].freeze
  SITUACOES = %w[ativa cancelada].freeze
  ALFABETO_DO_PROTOCOLO = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".chars.freeze

  belongs_to :lote
  belongs_to :confirmado_por, class_name: "Administrador", optional: true
  has_many :atletas, -> { order(:numero) }, dependent: :destroy, inverse_of: :equipe

  enum :status_pagamento, STATUS_DE_PAGAMENTO.index_with { |valor| valor }
  enum :situacao, SITUACOES.index_with { |valor| valor }

  scope :ativas, -> { where(situacao: "ativa") }

  before_validation :normalizar_campos
  before_validation :definir_protocolo, on: :create
  before_validation :numerar_atletas_e_definir_sexo, on: :create

  validates :categoria, inclusion: { in: CATEGORIAS.keys }
  validates :nome_equipe, presence: true, length: { in: 2..60 }
  validates :nome_equipe,
            uniqueness: {
              scope: :categoria, case_sensitive: false,
              conditions: -> { where(situacao: "ativa") },
              message: "já está sendo usado por outra equipe desta categoria"
            },
            if: :ativa?
  validates :whatsapp, presence: true
  validates :forma_pagamento, inclusion: { in: FORMAS_DE_PAGAMENTO }
  validates :valor_total, numericality: { greater_than: 0 }
  validates :codigo_pedido, :protocolo, presence: true
  validate :whatsapp_com_digitos_validos
  validate :declaracoes_obrigatorias, on: :create
  validate :quantidade_de_atletas
  validate :atletas_com_nomes_distintos

  def categoria_label
    CATEGORIAS.dig(categoria, :rotulo)
  end

  def lote_label
    lote&.rotulo
  end

  def registrar_pagamento!(novo_status, administrador)
    dados = { status_pagamento: novo_status }
    case novo_status
    when "pago" then dados.merge!(pago_em: Time.current, confirmado_por: administrador)
    when "pendente" then dados.merge!(pago_em: nil, confirmado_por: nil)
    end
    update!(dados)
  end

  def cancelar!
    update!(situacao: "cancelada", cancelada_em: Time.current)
  end

  private

  def normalizar_campos
    self.nome_equipe = nome_equipe.to_s.squish
    self.whatsapp = whatsapp.to_s.squish
    self.categoria = categoria.to_s.strip.downcase
  end

  def definir_protocolo
    return if protocolo.present?

    5.times do
      candidato = "CA-" + Array.new(8) { ALFABETO_DO_PROTOCOLO[SecureRandom.random_number(ALFABETO_DO_PROTOCOLO.size)] }.join
      next if self.class.exists?(protocolo: candidato)

      self.protocolo = candidato
      break
    end
  end

  # O servidor decide a numeração e o sexo; no trio misto, a 3ª atleta é mulher.
  def numerar_atletas_e_definir_sexo
    atletas.each_with_index do |atleta, indice|
      atleta.numero = indice + 1
      atleta.sexo = categoria == "trio" && indice == 2 ? "Feminino" : "Masculino"
    end
  end

  def whatsapp_com_digitos_validos
    return if whatsapp.blank?

    digitos = whatsapp.gsub(/\D/, "").size
    return if digitos.between?(10, 13)

    errors.add(:whatsapp, "deve ter DDD e número válidos (ex.: (62) 99999-9999)")
  end

  def declaracoes_obrigatorias
    errors.add(:base, "Aceite os termos e a política de privacidade para continuar.") if aceitou_termos_em.blank?
    unless declarou_serie_c
      errors.add(:base, "É necessário declarar que nenhum atleta pertence às Séries A ou B nem disputou o Open Goiânia.")
    end
    unless declarou_ciencia_sol
      errors.add(:base, "É necessário declarar ciência de que as partidas ocorrem ao ar livre, sob sol quente.")
    end
  end

  def quantidade_de_atletas
    esperado = CATEGORIAS.dig(categoria, :quantidade)
    return if esperado.nil?

    informados = atletas.reject(&:marked_for_destruction?).size
    return if informados == esperado

    errors.add(:base, "#{categoria_label} exige #{esperado} atletas (informados: #{informados}).")
  end

  def atletas_com_nomes_distintos
    nomes = atletas.map { |atleta| Atleta.normalizar_nome(atleta.nome) }.reject(&:blank?)
    errors.add(:base, "Há atletas repetidos na mesma equipe.") if nomes.uniq.size != nomes.size
  end
end
