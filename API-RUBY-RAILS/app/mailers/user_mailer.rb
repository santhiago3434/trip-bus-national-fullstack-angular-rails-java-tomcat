class UserMailer < ApplicationMailer
  default from: 'no-reply@tripbusnational.com'

  # 🔁 PADRÃO: logo inline (CID) pra aparecer no e-mail sem depender de host externo.
  LOGO_PATH = Rails.root.join('app', 'assets', 'images', 'trip-bus-logo.png')

  # ⭐ LÓGICA: URL do frontend vem do ENV (não chumbada). Default = 4300 (porta do host).
  FRONTEND_URL = ENV.fetch('FRONTEND_URL', 'http://localhost:4300')

  def welcome_email(user)
    @user = user
    @home_url = "#{FRONTEND_URL}/#/home"
    anexar_logo
    mail(to: @user.email, subject: 'Bem-vindo(a) à Trip Bus National! 🌴')
  end

  def confirmation_email(user)
    @user = user
    @confirm_url = "#{FRONTEND_URL}/#/confirmar-conta?token=#{user.confirmation_token}"
    anexar_logo
    mail(to: @user.email, subject: 'Confirme sua conta - Trip Bus National')
  end

  def reset_password_email(user)
    @user = user
    @reset_url = "#{FRONTEND_URL}/#/reset-password?token=#{user.reset_password_token}"
    anexar_logo
    mail(to: @user.email, subject: 'Trip Bus National — Reset your password')
  end

  private

  def anexar_logo
    attachments.inline['trip-bus-logo.png'] = File.read(LOGO_PATH) if File.exist?(LOGO_PATH)
  end
end
