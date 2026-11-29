# Dados iniciais: lotes, configuração do evento e primeiro administrador.
# Rode com: bin/rails db:seed   (é seguro rodar mais de uma vez; não sobrescreve ajustes feitos depois)

lotes = [
  { numero: 1, rotulo: "1º Lote (Até 05/12)", periodo: "Até 05/12", preco_por_atleta: 45, inicio_em: nil, fim_em: Date.new(2026, 12, 5) },
  { numero: 2, rotulo: "2º Lote (06 e 07/12)", periodo: "06 e 07/12", preco_por_atleta: 50, inicio_em: Date.new(2026, 12, 6), fim_em: Date.new(2026, 12, 7) },
  { numero: 3, rotulo: "3º Lote (Dia 08/12)", periodo: "Dia 08/12", preco_por_atleta: 60, inicio_em: Date.new(2026, 12, 8), fim_em: Date.new(2026, 12, 8) }
]
lotes.each do |dados|
  lote = Lote.find_or_initialize_by(numero: dados[:numero])
  lote.assign_attributes(dados) if lote.new_record?
  lote.save!
end

Configuracao.atual

email = ENV["ADMIN_EMAIL"].to_s.strip
senha = ENV["ADMIN_SENHA"].to_s
if email.present? && senha.present?
  Administrador.find_or_create_by!(email: email.downcase) do |admin|
    admin.nome = ENV.fetch("ADMIN_NOME", "Organização")
    admin.password = senha
  end
  puts "Administrador #{email} pronto."
elsif Rails.env.production?
  abort "Defina ADMIN_EMAIL e ADMIN_SENHA para criar o primeiro administrador."
else
  puts "Dica: defina ADMIN_EMAIL e ADMIN_SENHA no .env para criar o primeiro administrador."
end
