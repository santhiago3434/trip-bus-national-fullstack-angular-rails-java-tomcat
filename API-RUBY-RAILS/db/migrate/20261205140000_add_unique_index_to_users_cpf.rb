class AddUniqueIndexToUsersCpf < ActiveRecord::Migration[7.0]
  def up
    # Normaliza CPFs já existentes (só dígitos) antes de criar o índice único
    execute "UPDATE users SET cpf = REGEXP_REPLACE(cpf, '[^0-9]', '') WHERE cpf IS NOT NULL AND cpf <> ''"
    add_index :users, :cpf, unique: true
  end

  def down
    remove_index :users, :cpf
  end
end
