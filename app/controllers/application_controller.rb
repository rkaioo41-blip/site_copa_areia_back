class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render_erro("Registro não encontrado.", :not_found, "nao_encontrado")
  end

  rescue_from ActionController::ParameterMissing do |erro|
    render_erro("Dado obrigatório ausente: #{erro.param}.", :bad_request, "parametro_ausente")
  end

  rescue_from ActionController::BadRequest do |erro|
    render_erro(erro.message.presence || "Requisição inválida.", :bad_request, "requisicao_invalida")
  end

  rescue_from ActiveRecord::RecordInvalid do |erro|
    mensagens = erro.record.errors.full_messages
    render_erro(mensagens.first || "Dados inválidos.", :unprocessable_entity, "dados_invalidos", mensagens)
  end

  rescue_from Inscricoes::Erro do |erro|
    render_erro(erro.message, erro.status, erro.codigo, erro.detalhes)
  end

  private

  def render_erro(mensagem, status, codigo, detalhes = nil)
    render json: { erro: mensagem, codigo: codigo, detalhes: detalhes }.compact, status: status
  end
end
