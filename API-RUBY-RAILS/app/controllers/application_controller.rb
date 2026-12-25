class ApplicationController < ActionController::API

  private

  def authenticate_user!
    token   = request.headers['Authorization']&.split(' ')&.last
    payload = JwtService.decode(token)

    unless payload
      return render json: { error: 'Token inválido ou expirado' }, status: :unauthorized
    end

    @current_user = User.find_by(id: payload[:user_id])
    unless @current_user
      return render json: { error: 'Usuário não encontrado' }, status: :unauthorized
    end

    # ⭐ LÓGICA: se a versão do token não bate com a do usuário, a sessão foi revogada
    # (ex.: a senha foi trocada depois que este token foi emitido).
    if payload[:token_version].to_i != @current_user.token_version
      render json: { error: 'Sessão expirada. Faça login novamente.' }, status: :unauthorized
    end
  end

end
