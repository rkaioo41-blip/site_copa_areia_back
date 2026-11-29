# Quem pode entrar na área da organização.
class Administrador < ApplicationRecord
  has_secure_password

  has_many :sessoes, class_name: "Sessao", dependent: :destroy

  before_validation { self.email = email.to_s.strip.downcase }

  validates :nome, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 10, message: "deve ter pelo menos 10 caracteres" }, allow_nil: true

  # Retorna o administrador se e-mail e senha conferem; senão, nil.
  # Faz uma comparação "de mentira" quando o e-mail não existe, para o tempo de resposta
  # não revelar quais e-mails estão cadastrados.
  def self.autenticar(email, senha)
    administrador = find_by(email: email.to_s.strip.downcase, ativo: true)
    if administrador
      administrador.authenticate(senha.to_s) || nil
    else
      BCrypt::Password.new(digest_falso).is_password?(senha.to_s)
      nil
    end
  end

  def self.digest_falso
    @digest_falso ||= BCrypt::Password.create("senha-que-nao-existe", cost: BCrypt::Engine.cost).to_s
  end
end
