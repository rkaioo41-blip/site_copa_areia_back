class CriarConfiguracoes < ActiveRecord::Migration[8.0]
  def change
    # Tabela de linha única (id = 1) com as configurações do evento.
    create_table :configuracoes do |t|
      t.references :lote_manual, foreign_key: { to_table: :lotes, on_delete: :nullify }
      t.boolean :inscricoes_abertas, null: false, default: true
      t.integer :limite_equipes
      t.string :versao_termos, null: false, default: "2026-1"
      t.timestamps

      t.check_constraint "id = 1", name: "configuracoes_linha_unica"
      t.check_constraint "limite_equipes IS NULL OR limite_equipes > 0", name: "configuracoes_limite_positivo"
    end
  end
end
