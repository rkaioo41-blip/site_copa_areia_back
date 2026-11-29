module Api
  module V1
    module Administracao
      # Totais calculados pelo banco (equipes, atletas e financeiro).
      class ResumoController < BaseController
        def show
          ativas = Equipe.ativas
          valores = ativas.group(:status_pagamento).sum(:valor_total)
          quantidades = ativas.group(:status_pagamento).count
          por_categoria = ativas.group(:categoria).count
          atletas = Atleta.joins(:equipe).merge(ativas)

          arrecadado = valores.fetch("pago", 0)
          a_receber = valores.fetch("pendente", 0)
          reembolsado = valores.fetch("reembolsado", 0)
          total_gastos = Gasto.sum(:valor)

          render json: {
            equipes: {
              total: ativas.count,
              pagas: quantidades.fetch("pago", 0),
              pendentes: quantidades.fetch("pendente", 0),
              reembolsadas: quantidades.fetch("reembolsado", 0),
              duplas: por_categoria.fetch("dupla", 0),
              trios: por_categoria.fetch("trio", 0)
            },
            atletas: {
              total: atletas.count,
              alertas_saude: atletas.where.not(problema_respiratorio: "Não").count
            },
            financeiro: {
              arrecadado: arrecadado.to_f,
              a_receber: a_receber.to_f,
              reembolsado: reembolsado.to_f,
              total_gastos: total_gastos.to_f,
              saldo_liquido: (arrecadado - total_gastos).to_f,
              quantidade_gastos: Gasto.count
            }
          }
        end
      end
    end
  end
end
