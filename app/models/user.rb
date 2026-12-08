class User < ApplicationRecord

  enum :role, { father: 'father', mother: 'mother', child: 'child', guest: 'guest', inactive: 'inactive' }

  EMAIL_REGEX = %r{\A(?:[a-z\d!#$%&'*+\-/=?\^_`{|}~]+|\.)+@[a-z\d-]+(?:\.[a-z\d-]+)*\Z}i.freeze
  ACCESS_TOKEN_EXPIRES_IN = 1.week

  has_secure_password validations: false

  has_many :comments, dependent: :destroy
  has_many :entries, dependent: :destroy
  has_many :lessons, dependent: :destroy
  has_many :log_entries, dependent: :destroy
  has_many :notes, dependent: :destroy
  has_many :photos, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: EMAIL_REGEX }
  validates :password, length: { minimum: 4, maximum: 72 }, allow_blank: true

  scope :guest, -> { where(role: :guest) }

  def self.sanitize_settings(raw)
    hash =
      case raw
      when ActionController::Parameters
        raw.to_unsafe_h
      when Hash
        raw
      else
        {}
      end
    normalize_settings_value(hash)
  end

  def self.normalize_settings_value(value)
    case value
    when ActionController::Parameters
      normalize_settings_value(value.to_unsafe_h)
    when Hash
      value.each_with_object({}) do |(k, v), acc|
        acc[k.to_s] = normalize_settings_value(v)
      end
    when Array
      value.map { |item| normalize_settings_value(item) }
    else
      value
    end
  end
  private_class_method :normalize_settings_value

  def parent?
    father? || mother?
  end

  def users_whose_entries_i_can_edit
    return User.where(role: %w[father mother child]).order(born_at: :asc) if parent?
    return User.where(id: id) if child?
    User.where(id: [])
  end

  def random_entry_on_the_same_day_of_the_year
    return unless born_at?
    year_span = Time.current.year - born_at.year
    25.times do
      same_day_different_year = (rand(year_span) + 1).years.ago.all_day
      entry = entries.find_by(at: same_day_different_year)
      return entry if entry.present?
    end
    nil
  end

  def log(action)
    touch(:viewed_blog_at) if action.to_s == 'blog'
    log_entries.create(action: action)
  end

  def entry_for_today
    entries.find_by(at: Time.current.all_day)
  end

  def grant_access
    self.access_token = SecureRandom.urlsafe_base64(16)
    self.access_token_expires_at = ACCESS_TOKEN_EXPIRES_IN.from_now
  end

  def grant_access!
    grant_access
    save!
  end

  def contrast_color
    return '#000000' if color.blank?
    r, g, b = color.delete('#').scan(/../).map(&:hex)
    yiq = ((r * 299) + (g * 587) + (114 * b)) / 1000
    yiq >= 128 ? '#000000' : '#ffffff'
  end

  def replacements
    raw = settings.is_a?(Hash) ? settings['replacements'] : {}
    raw.is_a?(Hash) ? raw : {}
  end

end
