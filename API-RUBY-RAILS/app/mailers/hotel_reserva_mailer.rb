class HotelReservaMailer < ApplicationMailer
  default from: 'contato@tripbusnational.com'

  # Confirmação de uma reserva de hotel. Vai para o e-mail do usuário dono da reserva.
  def confirmacao_reserva(reserva)
    @reserva = reserva
    @hotel   = reserva.hotel
    mail(to: @reserva.user.email, subject: "Reserva confirmada - #{@hotel.name} (#{@reserva.codigo})")
  end
end
