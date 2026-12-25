class AddTokenVersionToUsers < ActiveRecord::Migration[7.0]
  def change
    # Cada troca de senha incrementa isso → tokens antigos deixam de valer.
    add_column :users, :token_version, :integer, default: 0, null: false
  end
end
