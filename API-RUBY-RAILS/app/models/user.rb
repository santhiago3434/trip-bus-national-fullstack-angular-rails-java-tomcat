class User < ApplicationRecord
  has_secure_password

  has_many :reservas, dependent: :destroy
  has_many :hotel_reservas, dependent: :destroy
  has_many :password_histories, dependent: :destroy

  validates :email, presence: true,
                    uniqueness: { message: 'já está cadastrado' },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: 'inválido' }
  validates :name, presence: true
  validates :password, length: { minimum: 8, message: 'deve ter ao menos 8 caracteres' },
                       format: {
                         with: /\A(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+\z/,
                         message: 'precisa de 1 maiúscula, 1 número e 1 caractere especial'
                       },
                       if: -> { new_record? || !password.nil? }
  # CPF: validado só na CRIAÇÃO (não bloqueia updates de contas antigas)
  validates :cpf, presence: { message: 'é obrigatório' },
                  uniqueness: { message: 'já está cadastrado' },
                  on: :create
  validate :cpf_valido, on: :create

  before_validation :normalizar_campos
  before_create :set_confirmation_token

  # ---------- Reset de senha ----------
  # Gera token de reset válido por 1 hora
  def generate_reset_password_token!
    self.reset_password_token = SecureRandom.urlsafe_base64(32)
    self.reset_password_expires_at = 1.hour.from_now
    save!
  end

  def reset_password_token_valid?
    reset_password_expires_at.present? && reset_password_expires_at > Time.now
  end

  # ---------- Confirmação de conta (double opt-in) ----------
  def confirmed?
    confirmed_at.present?
  end

  # Confirma a conta e INVALIDA o token (uso único: o mesmo link não serve 2x)
  def confirm!
    update_columns(confirmed_at: Time.current, confirmation_token: nil)
  end

  # ---------- Histórico de senhas (reúso bloqueado) ----------
  HISTORICO_SENHAS = 5   # bloqueia reaproveitar a atual + as últimas 5 senhas

  # A senha (texto) é igual à atual OU a alguma das últimas usadas?
  def password_reused?(plain)
    digests = [password_digest] +
              password_histories.order(created_at: :desc).limit(HISTORICO_SENHAS).pluck(:password_digest)
    digests.compact.any? { |digest| BCrypt::Password.new(digest).is_password?(plain) }
  end

  # Arquiva um hash antigo e mantém só os últimos HISTORICO_SENHAS
  def archive_password!(old_digest)
    password_histories.create!(password_digest: old_digest)
    excedentes = password_histories.order(created_at: :desc).offset(HISTORICO_SENHAS).pluck(:id)
    password_histories.where(id: excedentes).delete_all if excedentes.any?
  end

  private

  def set_confirmation_token
    self.confirmation_token   = SecureRandom.urlsafe_base64(32)
    self.confirmation_sent_at = Time.current
  end

  # Normaliza antes de validar: e-mail minúsculo, CPF só com dígitos.
  def normalizar_campos
    self.email = email.downcase.strip if email.present?
    self.cpf   = cpf.gsub(/\D/, '')   if cpf.present?
  end

  # ⭐ Valida o CPF DE VERDADE: 11 dígitos + os 2 dígitos verificadores (algoritmo oficial).
  def cpf_valido
    return if cpf.blank?
    d = cpf.to_s.gsub(/\D/, '')
    if d.length != 11 || d.chars.uniq.length == 1   # rejeita 000..., 111..., etc.
      errors.add(:cpf, 'inválido')
      return
    end
    nums = d.chars.map(&:to_i)
    soma1 = (0..8).sum { |i| nums[i] * (10 - i) }
    dv1 = (soma1 % 11) < 2 ? 0 : 11 - (soma1 % 11)
    soma2 = (0..9).sum { |i| nums[i] * (11 - i) }
    dv2 = (soma2 % 11) < 2 ? 0 : 11 - (soma2 % 11)
    errors.add(:cpf, 'inválido') unless nums[9] == dv1 && nums[10] == dv2
  end
end
