class CriarGastos < ActiveRecord::Migration[8.0]
  def change
    create_table :gastos do |t|
      t.string :descricao, null: false
      t.decimal :valor, precision: 12, scale: 2, null: false
      t.references :registrado_por, foreign_key: { to_table: :administradores, on_delete: :nullify }
      t.timestamps

      t.check_constraint "valor > 0", name: "gastos_valor_positivo"
    end

    add_index :gastos, :created_at
  end
end
