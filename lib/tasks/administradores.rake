namespace :administradores do
  desc "Cria um administrador: bin/rails administradores:criar NOME='Maria' EMAIL=maria@exemplo.com SENHA='uma-senha-longa'"
  task criar: :environment do
    admin = Administrador.create!(nome: ENV.fetch("NOME"), email: ENV.fetch("EMAIL"), password: ENV.fetch("SENHA"))
    puts "Administrador #{admin.email} criado."
  end

  desc "Troca a senha: bin/rails administradores:trocar_senha EMAIL=maria@exemplo.com SENHA='nova-senha-longa'"
  task trocar_senha: :environment do
    admin = Administrador.find_by!(email: ENV.fetch("EMAIL").strip.downcase)
    admin.update!(password: ENV.fetch("SENHA"))
    admin.sessoes.delete_all # derruba os logins antigos
    puts "Senha de #{admin.email} atualizada."
  end
end
