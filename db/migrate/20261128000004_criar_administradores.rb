class CriarAdministradores < ActiveRecord::Migration[8.0]
  def change
    create_table :administradores do |t|
      t.string :nome, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.boolean :ativo, null: false, default: true
      t.timestamps
    end

    add_index :administradores, "lower(email)", unique: true, name: "indice_administradores_email"
  end
end
