class CriarLotes < ActiveRecord::Migration[8.0]
  def change
    create_table :lotes do |t|
      t.integer :numero, null: false
      t.string :rotulo, null: false            # ex.: "1º Lote (Até 05/12)"
      t.string :periodo, null: false           # ex.: "Até 05/12"
      t.decimal :preco_por_atleta, precision: 10, scale: 2, null: false
      t.date :inicio_em                        # vazio = vale desde sempre (1º lote)
      t.date :fim_em, null: false
      t.timestamps

      t.check_constraint "preco_por_atleta > 0", name: "lotes_preco_positivo"
      t.check_constraint "inicio_em IS NULL OR fim_em >= inicio_em", name: "lotes_periodo_valido"
    end

    add_index :lotes, :numero, unique: true
  end
end
