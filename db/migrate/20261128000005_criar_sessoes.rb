class CriarSessoes < ActiveRecord::Migration[8.0]
  def change
    # Cada login gera um token aleatório; aqui guardamos só o "hash" dele (nunca o token).
    create_table :sessoes do |t|
      t.references :administrador, null: false, foreign_key: { to_table: :administradores, on_delete: :cascade }
      t.string :token_digest, null: false
      t.datetime :expira_em, null: false
      t.datetime :ultimo_uso_em
      t.timestamps
    end

    add_index :sessoes, :token_digest, unique: true
    add_index :sessoes, :expira_em
  end
end
