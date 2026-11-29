class AtletaSerializador
  def self.completo(atleta)
    {
      id: atleta.id,
      numero_atleta: atleta.numero,
      nome: atleta.nome,
      sexo: atleta.sexo,
      idade: atleta.idade,
      altura_cm: atleta.altura_cm,
      peso_kg: atleta.peso_kg.to_f,
      problema_respiratorio: atleta.problema_respiratorio,
      contato_emergencia: atleta.contato_emergencia
    }
  end

  # Versão devolvida ao atleta no comprovante (sem o contato de emergência).
  def self.comprovante(atleta)
    completo(atleta).except(:id, :contato_emergencia)
  end
end
