module Api
  module V1
    class UsersController < ApplicationController

      before_action :authenticate_user!

      # GET /api/v1/users/profile
      def profile
        render json: {
          user: { id: @current_user.id, name: @current_user.name, email: @current_user.email }
        }
      end

      # PATCH /api/v1/users/update_profile
      def update_profile
        if @current_user.update(update_params)
          render json: { message: 'Perfil atualizado com sucesso!' }
        else
          render json: { errors: @current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/users/account
      # Exclui APENAS a própria conta (LGPD). reservas/hotel_reservas caem em cascata.
      def destroy
        @current_user.destroy
        render json: { message: 'Conta excluída com sucesso.' }, status: :ok
      end

      # PATCH /api/v1/users/change_password
      # Troca de senha LOGADO: exige a senha atual (reautenticação) e bloqueia reúso.
      def change_password
        # ⭐ LÓGICA: só prossegue se a SENHA ATUAL bater (reautenticação)
        unless @current_user.authenticate(params[:current_password])
          return render json: { error: 'Senha atual incorreta.' }, status: :unprocessable_entity
        end

        nova_senha = params[:password].to_s

        if @current_user.password_reused?(nova_senha)
          return render json: { error: 'Você já usou esta senha. Escolha uma senha diferente das últimas utilizadas.' },
                        status: :unprocessable_entity
        end

        digest_antigo = @current_user.password_digest

        if @current_user.update(password: nova_senha, password_confirmation: params[:password_confirmation])
          @current_user.archive_password!(digest_antigo)
          @current_user.increment!(:token_version)   # ⭐ invalida TODAS as sessões
          render json: { message: 'Senha alterada com sucesso!' }, status: :ok
        else
          render json: { errors: @current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def update_params
        params.permit(:name, :email)
      end
    end
  end
end