class JwtService
  SECRET_KEY = Rails.application.secret_key_base

  # token_version entra no token: se a conta incrementar a versão, este token "morre".
  def self.encode(user_id:, token_version: 0)
    payload = {
      user_id:       user_id,
      token_version: token_version,
      exp:           24.hours.from_now.to_i,
      iat:           Time.now.to_i
    }
    JWT.encode(payload, SECRET_KEY, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: 'HS256' })
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end
end
