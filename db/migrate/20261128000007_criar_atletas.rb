class CriarAtletas < ActiveRecord::Migration[8.0]
  def change
    create_table :atletas do |t|
      t.references :equipe, null: false, foreign_key: { on_delete: :cascade }
      t.integer :numero, null: false
      t.string :nome, null: false
      t.string :sexo, null: false
      t.integer :idade, null: false
      t.integer :altura_cm, null: false
      t.decimal :peso_kg, precision: 5, scale: 1, null: false
      t.string :problema_respiratorio, null: false, default: "Não"
      t.string :contato_emergencia, null: false
      t.timestamps

      t.check_constraint "numero BETWEEN 1 AND 3", name: "atletas_numero_valido"
      t.check_constraint "sexo IN ('Masculino', 'Feminino')", name: "atletas_sexo_valido"
      t.check_constraint "idade BETWEEN 10 AND 99", name: "atletas_idade_valida"
      t.check_constraint "altura_cm BETWEEN 100 AND 250", name: "atletas_altura_valida"
      t.check_constraint "peso_kg BETWEEN 25 AND 250", name: "atletas_peso_valido"
    end

    add_index :atletas, %i[equipe_id numero], unique: true
    add_index :atletas, "lower(nome)", name: "indice_atletas_nome"
  end
end
