module Api
  module V1
    # Login e logout da organização.
    class SessoesController < ApplicationController
      include Autenticavel

      before_action :exigir_administrador!, only: :destroy

      def create
        administrador = Administrador.autenticar(params[:email], params[:senha])
        return render_erro("E-mail ou senha incorretos.", :unauthorized, "credenciais_invalidas") unless administrador

        Sessao.limpar_expiradas
        sessao, token = Sessao.iniciar!(administrador)
        Auditoria.registrar(administrador: administrador, acao: "login")

        render json: {
          token: token,
          expira_em: sessao.expira_em,
          administrador: { nome: administrador.nome, email: administrador.email }
        }, status: :created
      end

      def destroy
        Auditoria.registrar(administrador: administrador_atual, acao: "logout")
        @sessao.destroy!
        head :no_content
      end
    end
  end
end
