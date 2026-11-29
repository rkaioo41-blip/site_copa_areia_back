# Exige login da organização (cabeçalho "Authorization: Bearer <token>").
module Autenticavel
  extend ActiveSupport::Concern

  private

  def exigir_administrador!
    token = request.authorization.to_s[/\ABearer (.+)\z/, 1]
    @sessao = Sessao.encontrar_por_token(token)
    return if @sessao

    render_erro("Faça login para continuar.", :unauthorized, "nao_autenticado")
  end

  def administrador_atual
    @sessao.administrador
  end
end
