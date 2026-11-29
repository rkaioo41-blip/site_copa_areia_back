class CriarEquipes < ActiveRecord::Migration[8.0]
  def change
    create_table :equipes do |t|
      t.string :protocolo, null: false          # código que o atleta usa para consultar (ex.: CA-7K3M9XQ2)
      t.string :codigo_pedido, null: false      # impede inscrição duplicada se o atleta tocar duas vezes
      t.references :lote, null: false, foreign_key: true
      t.string :categoria, null: false
      t.string :nome_equipe, null: false
      t.string :whatsapp, null: false
      t.string :forma_pagamento, null: false
      t.decimal :valor_total, precision: 10, scale: 2, null: false

      t.string :status_pagamento, null: false, default: "pendente"
      t.datetime :pago_em
      t.references :confirmado_por, foreign_key: { to_table: :administradores, on_delete: :nullify }

      t.string :situacao, null: false, default: "ativa"
      t.datetime :cancelada_em

      # LGPD e regras do evento: o que foi aceito, quando e em qual versão do termo
      t.datetime :aceitou_termos_em, null: false
      t.string :versao_termos, null: false
      t.boolean :declarou_serie_c, null: false, default: false
      t.boolean :declarou_ciencia_sol, null: false, default: false

      t.timestamps

      t.check_constraint "categoria IN ('dupla', 'trio')", name: "equipes_categoria_valida"
      t.check_constraint "valor_total > 0", name: "equipes_valor_positivo"
      t.check_constraint "status_pagamento IN ('pendente', 'pago', 'reembolsado')", name: "equipes_status_pagamento_valido"
      t.check_constraint "situacao IN ('ativa', 'cancelada')", name: "equipes_situacao_valida"
      t.check_constraint "status_pagamento <> 'pago' OR pago_em IS NOT NULL", name: "equipes_pago_tem_data"
      t.check_constraint "situacao <> 'cancelada' OR cancelada_em IS NOT NULL", name: "equipes_cancelada_tem_data"
      t.check_constraint "declarou_serie_c AND declarou_ciencia_sol", name: "equipes_declaracoes_obrigatorias"
    end

    add_index :equipes, :protocolo, unique: true
    add_index :equipes, :codigo_pedido, unique: true
    add_index :equipes, :created_at
    add_index :equipes, :status_pagamento
    add_index :equipes, :situacao
    # Não pode haver duas equipes ativas com o mesmo nome na mesma categoria.
    add_index :equipes, "lower(nome_equipe), categoria",
              unique: true, where: "situacao = 'ativa'", name: "indice_equipes_nome_unico_ativo"
  end
end
