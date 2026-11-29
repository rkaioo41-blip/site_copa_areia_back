# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_28_000009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "unaccent"

  create_table "administradores", force: :cascade do |t|
    t.string "nome", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.boolean "ativo", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((email)::text)", name: "indice_administradores_email", unique: true
  end

  create_table "atletas", force: :cascade do |t|
    t.bigint "equipe_id", null: false
    t.integer "numero", null: false
    t.string "nome", null: false
    t.string "sexo", null: false
    t.integer "idade", null: false
    t.integer "altura_cm", null: false
    t.decimal "peso_kg", precision: 5, scale: 1, null: false
    t.string "problema_respiratorio", default: "Não", null: false
    t.string "contato_emergencia", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((nome)::text)", name: "indice_atletas_nome"
    t.index ["equipe_id", "numero"], name: "index_atletas_on_equipe_id_and_numero", unique: true
    t.index ["equipe_id"], name: "index_atletas_on_equipe_id"
    t.check_constraint "altura_cm >= 100 AND altura_cm <= 250", name: "atletas_altura_valida"
    t.check_constraint "idade >= 10 AND idade <= 99", name: "atletas_idade_valida"
    t.check_constraint "numero >= 1 AND numero <= 3", name: "atletas_numero_valido"
    t.check_constraint "peso_kg >= 25::numeric AND peso_kg <= 250::numeric", name: "atletas_peso_valido"
    t.check_constraint "sexo::text = ANY (ARRAY['Masculino'::character varying, 'Feminino'::character varying]::text[])", name: "atletas_sexo_valido"
  end

  create_table "auditorias", force: :cascade do |t|
    t.bigint "administrador_id"
    t.string "acao", null: false
    t.string "recurso_tipo"
    t.bigint "recurso_id"
    t.jsonb "alteracoes", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["administrador_id"], name: "index_auditorias_on_administrador_id"
    t.index ["created_at"], name: "index_auditorias_on_created_at"
    t.index ["recurso_tipo", "recurso_id"], name: "index_auditorias_on_recurso_tipo_and_recurso_id"
  end

  create_table "configuracoes", force: :cascade do |t|
    t.bigint "lote_manual_id"
    t.boolean "inscricoes_abertas", default: true, null: false
    t.integer "limite_equipes"
    t.string "versao_termos", default: "2026-1", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lote_manual_id"], name: "index_configuracoes_on_lote_manual_id"
    t.check_constraint "id = 1", name: "configuracoes_linha_unica"
    t.check_constraint "limite_equipes IS NULL OR limite_equipes > 0", name: "configuracoes_limite_positivo"
  end

  create_table "equipes", force: :cascade do |t|
    t.string "protocolo", null: false
    t.string "codigo_pedido", null: false
    t.bigint "lote_id", null: false
    t.string "categoria", null: false
    t.string "nome_equipe", null: false
    t.string "whatsapp", null: false
    t.string "forma_pagamento", null: false
    t.decimal "valor_total", precision: 10, scale: 2, null: false
    t.string "status_pagamento", default: "pendente", null: false
    t.datetime "pago_em"
    t.bigint "confirmado_por_id"
    t.string "situacao", default: "ativa", null: false
    t.datetime "cancelada_em"
    t.datetime "aceitou_termos_em", null: false
    t.string "versao_termos", null: false
    t.boolean "declarou_serie_c", default: false, null: false
    t.boolean "declarou_ciencia_sol", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((nome_equipe)::text), categoria", name: "indice_equipes_nome_unico_ativo", unique: true, where: "((situacao)::text = 'ativa'::text)"
    t.index ["codigo_pedido"], name: "index_equipes_on_codigo_pedido", unique: true
    t.index ["confirmado_por_id"], name: "index_equipes_on_confirmado_por_id"
    t.index ["created_at"], name: "index_equipes_on_created_at"
    t.index ["lote_id"], name: "index_equipes_on_lote_id"
    t.index ["protocolo"], name: "index_equipes_on_protocolo", unique: true
    t.index ["situacao"], name: "index_equipes_on_situacao"
    t.index ["status_pagamento"], name: "index_equipes_on_status_pagamento"
    t.check_constraint "categoria::text = ANY (ARRAY['dupla'::character varying, 'trio'::character varying]::text[])", name: "equipes_categoria_valida"
    t.check_constraint "declarou_serie_c AND declarou_ciencia_sol", name: "equipes_declaracoes_obrigatorias"
    t.check_constraint "situacao::text <> 'cancelada'::text OR cancelada_em IS NOT NULL", name: "equipes_cancelada_tem_data"
    t.check_constraint "situacao::text = ANY (ARRAY['ativa'::character varying, 'cancelada'::character varying]::text[])", name: "equipes_situacao_valida"
    t.check_constraint "status_pagamento::text <> 'pago'::text OR pago_em IS NOT NULL", name: "equipes_pago_tem_data"
    t.check_constraint "status_pagamento::text = ANY (ARRAY['pendente'::character varying, 'pago'::character varying, 'reembolsado'::character varying]::text[])", name: "equipes_status_pagamento_valido"
    t.check_constraint "valor_total > 0::numeric", name: "equipes_valor_positivo"
  end

  create_table "gastos", force: :cascade do |t|
    t.string "descricao", null: false
    t.decimal "valor", precision: 12, scale: 2, null: false
    t.bigint "registrado_por_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_gastos_on_created_at"
    t.index ["registrado_por_id"], name: "index_gastos_on_registrado_por_id"
    t.check_constraint "valor > 0::numeric", name: "gastos_valor_positivo"
  end

  create_table "lotes", force: :cascade do |t|
    t.integer "numero", null: false
    t.string "rotulo", null: false
    t.string "periodo", null: false
    t.decimal "preco_por_atleta", precision: 10, scale: 2, null: false
    t.date "inicio_em"
    t.date "fim_em", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["numero"], name: "index_lotes_on_numero", unique: true
    t.check_constraint "inicio_em IS NULL OR fim_em >= inicio_em", name: "lotes_periodo_valido"
    t.check_constraint "preco_por_atleta > 0::numeric", name: "lotes_preco_positivo"
  end

  create_table "sessoes", force: :cascade do |t|
    t.bigint "administrador_id", null: false
    t.string "token_digest", null: false
    t.datetime "expira_em", null: false
    t.datetime "ultimo_uso_em"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["administrador_id"], name: "index_sessoes_on_administrador_id"
    t.index ["expira_em"], name: "index_sessoes_on_expira_em"
    t.index ["token_digest"], name: "index_sessoes_on_token_digest", unique: true
  end

  add_foreign_key "atletas", "equipes", on_delete: :cascade
  add_foreign_key "auditorias", "administradores", on_delete: :nullify
  add_foreign_key "configuracoes", "lotes", column: "lote_manual_id", on_delete: :nullify
  add_foreign_key "equipes", "administradores", column: "confirmado_por_id", on_delete: :nullify
  add_foreign_key "equipes", "lotes"
  add_foreign_key "gastos", "administradores", column: "registrado_por_id", on_delete: :nullify
  add_foreign_key "sessoes", "administradores", on_delete: :cascade
end
