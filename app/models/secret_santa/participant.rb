# Someone in a Secret Santa. Their token is the secret part of the link to their page,
# where they see who they're buying for once the names are drawn, in their language.
# The token stays the same when the names are drawn again, so a link only needs sending once.
class SecretSanta::Participant < ApplicationRecord
  LANGUAGES = { "en" => "English", "pt" => "Português", "ca" => "Català" }.freeze

  belongs_to :secret_santa
  belongs_to :recipient, class_name: "SecretSanta::Participant", optional: true

  has_secure_token

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, uniqueness: { scope: :secret_santa_id, case_sensitive: false }
  validates :locale, inclusion: { in: LANGUAGES.keys }

  scope :alphabetical, -> { order(Arel.sql("name COLLATE NOCASE"), :id) }

  def language
    LANGUAGES[locale]
  end
end
