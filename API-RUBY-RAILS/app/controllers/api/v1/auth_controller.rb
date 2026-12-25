module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate_user!, only: [:me]

      # POST /api/v1/auth/register
      def register
        user = User.new(user_params)
        if user.save
          # ⭐ LÓGICA: NÃO loga automático. Manda e-mail de confirmação; conta nasce "pendente".
          UserMailer.confirmation_email(user).deliver_later
          render json: {
            message: 'Conta criada! Enviamos um e-mail de confirmação. Confirme para poder entrar.'
          }, status: :created
        else
          render json: {
            error:  user.errors.messages.values.flatten.first,
            fields: user.errors.messages.transform_values(&:first)
          }, status: :unprocessable_entity
        end
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: params[:email]&.downcase)
        if user&.authenticate(params[:password])
          # ⭐ LÓGICA: bloqueia login de conta não confirmada
          unless user.confirmed?
            return render json: { error: 'Confirme seu e-mail antes de entrar. Verifique sua caixa de entrada.' }, status: :forbidden
          end
          token = JwtService.encode(user_id: user.id, token_version: user.token_version)
          render json: {
            message: 'Login successful!',
            token: token,
            user: { id: user.id, name: user.name, email: user.email }
          }, status: :ok
        else
          render json: { error: 'Invalid email or password.' }, status: :unauthorized
        end
      end

      # POST /api/v1/auth/confirm
      def confirm_account
        user = User.find_by(confirmation_token: params[:token])

        # ⭐ LÓGICA: token nil/inexistente = link inválido ou JÁ USADO (uso único)
        if user.nil?
          return render json: { error: 'Link de confirmação inválido ou já utilizado.' }, status: :unprocessable_entity
        end
        if user.confirmed?
          return render json: { message: 'Conta já confirmada. É só fazer login.' }, status: :ok
        end

        user.confirm!                                   # grava confirmed_at e ZERA o token
        UserMailer.welcome_email(user).deliver_later    # boas-vindas só depois de confirmar
        render json: { message: 'Conta confirmada com sucesso! Agora você já pode entrar.' }, status: :ok
      end

      # GET /api/v1/auth/me
      def me
        render json: {
          user: { id: @current_user.id, name: @current_user.name, email: @current_user.email }
        }, status: :ok
      end

      # POST /api/v1/auth/forgot_password
      def forgot_password
        user = User.find_by(email: params[:email]&.downcase)
        if user
          user.generate_reset_password_token!
          UserMailer.reset_password_email(user).deliver_now
        end
        render json: { message: 'If this email is registered, a reset link has been sent.' }, status: :ok
      end

      # POST /api/v1/auth/reset_password
      def reset_password
        user = User.find_by(reset_password_token: params[:token])

        if user.nil? || !user.reset_password_token_valid?
          render json: { error: 'Invalid or expired reset link.' }, status: :unprocessable_entity
          return
        end

        nova_senha = params[:password].to_s

        # ⭐ reaproveitamento bloqueado (lógica no model, compartilhada com change_password)
        if user.password_reused?(nova_senha)
          render json: { error: 'Você já usou esta senha. Escolha uma senha diferente das últimas utilizadas.' },
                 status: :unprocessable_entity
          return
        end

        digest_antigo = user.password_digest   # guarda o hash ATUAL antes de trocar

        # ⭐ ao trocar a senha, ZERA o token (link de uso único)
        if user.update(
          password: nova_senha,
          password_confirmation: params[:password_confirmation],
          reset_password_token: nil,
          reset_password_expires_at: nil
        )
          user.archive_password!(digest_antigo)
          user.increment!(:token_version)   # ⭐ invalida sessões antigas
          render json: { message: 'Password updated successfully!' }, status: :ok
        else
          render json: {
            error:  user.errors.messages.values.flatten.first,
            fields: user.errors.messages.transform_values(&:first)
          }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.permit(:name, :email, :password, :password_confirmation, :cpf)
      end
    end
  end
end
