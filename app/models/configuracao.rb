# Configurações do evento (existe sempre uma única linha, com id = 1).
class Configuracao < ApplicationRecord
  MOTIVOS_DE_ENCERRAMENTO = {
    "fechadas_pela_organizacao" => "As inscrições estão temporariamente fechadas. Fale com a organização.",
    "prazo_encerrado" => "O prazo de inscrições foi encerrado.",
    "vagas_esgotadas" => "As vagas foram esgotadas."
  }.freeze

  belongs_to :lote_manual, class_name: "Lote", optional: true

  validates :limite_equipes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :versao_termos, presence: true

  def self.atual
    find_or_create_by!(id: 1)
  end

  # Lote escolhido à mão pela organização ou, se não houver, o lote da data de hoje.
  def lote_vigente(hoje = Date.current)
    lote_manual || Lote.na_data(hoje).first
  end

  # Fonte única de verdade sobre "dá para se inscrever agora?" (usada na tela e no cadastro).
  def estado_das_inscricoes(hoje = Date.current)
    return { abertas: false, motivo: "fechadas_pela_organizacao", lote: nil } unless inscricoes_abertas

    lote = lote_vigente(hoje)
    return { abertas: false, motivo: "prazo_encerrado", lote: nil } if lote.nil?

    if limite_equipes && Equipe.ativas.count >= limite_equipes
      return { abertas: false, motivo: "vagas_esgotadas", lote: lote }
    end

    { abertas: true, motivo: nil, lote: lote }
  end
end
