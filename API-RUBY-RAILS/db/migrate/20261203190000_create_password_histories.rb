class CreatePasswordHistories < ActiveRecord::Migration[7.0]
  def change
    create_table :password_histories do |t|
      t.references :user, null: false, foreign_key: true
      t.string :password_digest, null: false   # hash bcrypt de uma senha ANTIGA
      t.timestamps
    end
  end
end
