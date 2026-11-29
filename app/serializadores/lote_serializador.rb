class LoteSerializador
  def self.publico(lote)
    {
      numero: lote.numero,
      titulo: lote.titulo,
      rotulo: lote.rotulo,
      periodo: lote.periodo,
      preco_por_atleta: lote.preco_por_atleta.to_f,
      preco_dupla: lote.preco_equipe("dupla").to_f,
      preco_trio: lote.preco_equipe("trio").to_f
    }
  end

  def self.completo(lote)
    publico(lote).merge(id: lote.id, inicio_em: lote.inicio_em, fim_em: lote.fim_em)
  end
end
