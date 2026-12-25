# frozen_string_literal: true
#
# Rate limiting (proteção contra força bruta e abuso).
# ⭐ LÓGICA: limita tentativas por e-mail/IP nos endpoints sensíveis de autenticação.

class Rack::Attack
  ### Login: no máximo 5 tentativas por e-mail a cada 20s (trava brute force de senha)
  throttle('login/email', limit: 5, period: 20.seconds) do |req|
    if req.path == '/api/v1/auth/login' && req.post?
      req.params['email'].to_s.downcase.presence
    end
  end

  ### Login por IP também (caso variem o e-mail): 20 tentativas por minuto
  throttle('login/ip', limit: 20, period: 1.minute) do |req|
    req.ip if req.path == '/api/v1/auth/login' && req.post?
  end

  ### Esqueci a senha: no máximo 3 pedidos por IP a cada 15min (evita e-mail bombing)
  throttle('forgot/ip', limit: 3, period: 15.minutes) do |req|
    req.ip if req.path == '/api/v1/auth/forgot_password' && req.post?
  end

  ### Cadastro: no máximo 5 contas por IP a cada 10min
  throttle('register/ip', limit: 5, period: 10.minutes) do |req|
    req.ip if req.path == '/api/v1/auth/register' && req.post?
  end

  ### Resposta padrão quando estoura o limite: 429 + JSON
  self.throttled_responder = lambda do |req|
    retry_after = (req.env['rack.attack.match_data'] || {})[:period]
    [
      429,
      { 'Content-Type' => 'application/json', 'Retry-After' => retry_after.to_s },
      [{ error: 'Muitas tentativas. Tente novamente em instantes.' }.to_json]
    ]
  end
end
