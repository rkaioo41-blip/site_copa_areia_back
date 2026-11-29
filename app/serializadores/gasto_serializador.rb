class GastoSerializador
  def self.completo(gasto)
    {
      id: gasto.id,
      descricao: gasto.descricao,
      valor: gasto.valor.to_f,
      registrado_por: gasto.registrado_por&.nome,
      created_at: gasto.created_at
    }
  end
end
