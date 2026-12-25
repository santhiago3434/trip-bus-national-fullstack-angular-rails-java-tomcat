# Guarda os hashes (bcrypt) de senhas JÁ USADAS por um usuário,
# para impedir o reaproveitamento das últimas senhas no reset.
class PasswordHistory < ApplicationRecord
  belongs_to :user
end
