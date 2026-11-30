Rails.application.routes.draw do
  # Verificação de saúde (usada pela hospedagem)
  get "saude", to: "saude#show"

  namespace :api do
    namespace :v1 do
      # ---------- Público (atletas) ----------
      get "lote_atual", to: "lotes#atual"
      resources :inscricoes, only: %i[create show], param: :protocolo
      get "inscritos", to: "inscritos#index" # lista pública (só nome da equipe e categoria)

      # ---------- Login da organização ----------
      resource :sessao, only: %i[create destroy], controller: "sessoes"

      # ---------- Área da organização (exige login) ----------
      namespace :administracao do
        resources :equipes, only: %i[index show update] do
          member do
            patch :pagamento
            post :cancelar
          end
        end
        resources :gastos, only: %i[index create destroy]
        resource :resumo, only: :show, controller: "resumo"
        resource :configuracao, only: %i[show update], controller: "configuracoes"
        resources :lotes, only: %i[index update]
        resources :auditorias, only: :index
      end
    end
  end
end
