class HabilitarExtensoes < ActiveRecord::Migration[8.0]
  def change
    # Permite comparar nomes ignorando acentos (João = Joao) ao detectar atleta repetido.
    enable_extension "unaccent"
  end
end
