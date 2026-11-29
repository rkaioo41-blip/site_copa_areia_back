# Login ativo de um administrador. O token em si nunca é guardado, só o hash dele.
class Sessao < ApplicationRecord
  DURACAO = 12.hours

  belongs_to :administrador

  scope :expiradas, -> { where("expira_em <= ?", Time.current) }

  # Cria a sessão e devolve [sessao, token]. O token só existe neste momento.
  def self.iniciar!(administrador)
    token = SecureRandom.urlsafe_base64(32)
    sessao = create!(administrador: administrador, token_digest: digest(token), expira_em: DURACAO.from_now)
    [sessao, token]
  end

  def self.encontrar_por_token(token)
    return if token.blank?

    sessao = where(token_digest: digest(token)).where("expira_em > ?", Time.current).includes(:administrador).first
    return unless sessao&.administrador&.ativo?

    sessao.update_columns(ultimo_uso_em: Time.current) if sessao.ultimo_uso_em.nil? || sessao.ultimo_uso_em < 5.minutes.ago
    sessao
  end

  def self.limpar_expiradas
    expiradas.delete_all
  end

  def self.digest(token)
    OpenSSL::Digest::SHA256.hexdigest(token.to_s)
  end
end
