class CriarAuditorias < ActiveRecord::Migration[8.0]
  def change
    # Registro de "quem fez o quê" na área da organização.
    create_table :auditorias do |t|
      t.references :administrador, foreign_key: { to_table: :administradores, on_delete: :nullify }
      t.string :acao, null: false
      t.string :recurso_tipo
      t.bigint :recurso_id
      t.jsonb :alteracoes, null: false, default: {}
      t.datetime :created_at, null: false
    end

    add_index :auditorias, %i[recurso_tipo recurso_id]
    add_index :auditorias, :created_at
  end
end
