module Api
  module V1
    # Lista pública das equipes inscritas.
    # Por privacidade (LGPD) mostra apenas o nome da equipe e a categoria; nunca atletas, WhatsApp ou saúde.
    class InscritosController < ApplicationController
      def index
        limite = Configuracao.atual.limite_equipes
        linhas = Equipe.ativas.order(Arel.sql("lower(nome_equipe)")).pluck(:nome_equipe, :categoria, :status_pagamento)

        render json: {
          total: linhas.size,
          duplas: linhas.count { |_nome, categoria, _status| categoria == "dupla" },
          trios: linhas.count { |_nome, categoria, _status| categoria == "trio" },
          limite_equipes: limite,
          vagas_restantes: limite && [limite - linhas.size, 0].max,
          equipes: linhas.map do |nome, categoria, status|
            {
              nome_equipe: nome,
              categoria: categoria,
              categoria_label: Equipe::CATEGORIAS.dig(categoria, :rotulo),
              confirmada: status == "pago"
            }
          end
        }
      end
    end
  end
end