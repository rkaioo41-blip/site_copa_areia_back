module Api
  module V1
    module Administracao
      # Tudo dentro de /api/v1/administracao exige login.
      class BaseController < ApplicationController
        include Autenticavel

        before_action :exigir_administrador!
      end
    end
  end
end
