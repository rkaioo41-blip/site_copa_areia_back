class EquipeSerializador
  # Resposta da inscrição: o que o atleta recebe como comprovante.
  def self.comprovante(equipe)
    consulta(equipe).merge(
      atletas: equipe.atletas.map { |atleta| AtletaSerializador.comprovante(atleta) }
    )
  end

  # Consulta pública por protocolo: só o essencial, sem dados dos atletas.
  def self.consulta(equipe)
    {
      protocolo: equipe.protocolo,
      nome_equipe: equipe.nome_equipe,
      categoria: equipe.categoria,
      categoria_label: equipe.categoria_label,
      forma_pagamento: equipe.forma_pagamento,
      valor_total: equipe.valor_total.to_f,
      lote_label: equipe.lote_label,
      status_pagamento: equipe.status_pagamento,
      situacao: equipe.situacao,
      created_at: equipe.created_at
    }
  end

  # Versão completa, só para a organização.
  def self.completo(equipe)
    consulta(equipe).merge(
      id: equipe.id,
      whatsapp: equipe.whatsapp,
      lote_numero: equipe.lote&.numero,
      pago: equipe.pago?,
      pago_em: equipe.pago_em,
      confirmado_por: equipe.confirmado_por&.nome,
      cancelada_em: equipe.cancelada_em,
      aceitou_termos_em: equipe.aceitou_termos_em,
      versao_termos: equipe.versao_termos,
      atletas: equipe.atletas.map { |atleta| AtletaSerializador.completo(atleta) }
    )
  end
end
