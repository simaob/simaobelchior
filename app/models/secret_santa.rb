# A Secret Santa for family or friends: who's in it, who won't draw whom, and how much to spend.
# Each person gets a link of their own (see SecretSanta::Participant) to a page that shows
# who they're buying for, see SecretSantasController. The reveal token is the secret part of
# one more link, to open the presents together on the day, see SecretSantaRevealsController.
class SecretSanta < ApplicationRecord
  has_many :exclusions, dependent: :destroy
  has_many :participants, -> { alphabetical }, dependent: :destroy

  has_secure_token :reveal_token

  # The people to add when making a new Secret Santa, one per line, and the language of their pages
  attribute :people, :string
  attribute :people_locale, :string, default: "en"

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true
  validates :budget, numericality: { only_integer: true, greater_than: 0 }

  before_validation :add_people, on: :create

  def drawn?
    drawn_at.present?
  end

  # Gives everyone someone to buy for, following the exclusions. Returns false, with the
  # reason in errors, when that can't be done.
  def draw
    people = participants.to_a
    return cannot_draw("Add at least two people before drawing names.") if people.size < 2

    matches = Draw.new(people, kept_apart).matches
    return cannot_draw("There's no way to draw names with these rules. Remove a rule or add someone.") unless matches

    transaction do
      # Cleared first, since nobody can be two people's recipient even for a moment
      participants.update_all(recipient_id: nil)
      matches.each { |giver, recipient| giver.update!(recipient: recipient) }
      update!(drawn_at: Time.current)
    end
    true
  end

  # Takes someone out. After the draw, it mends the draw around them (see Draw#mend), so
  # only whoever drew them gets someone new, or two people when the rules need a swap.
  # Returns the people with someone new, or nil when the draw couldn't be mended and was
  # cleared, so the names need drawing again.
  def remove(leaving)
    unless drawn?
      leaving.destroy
      return []
    end

    people = participants.includes(:recipient).to_a
    mended = Draw.new(people - [ leaving ], kept_apart).mend(people.index_with(&:recipient), leaving)
    changed = mended&.select { |giver, recipient| giver.recipient != recipient }

    transaction do
      leaving.destroy
      if changed
        # Freed first, since nobody can be two people's recipient even for a moment
        participants.where(id: changed.keys).update_all(recipient_id: nil)
        changed.each { |giver, recipient| giver.update!(recipient: recipient) }
      else
        clear_draw
      end
    end
    changed&.keys
  end

  # Called when the people or the rules change, so the names need drawing again.
  # Returns whether there was a draw to clear.
  def clear_draw
    return false unless drawn?

    transaction do
      participants.update_all(recipient_id: nil)
      update!(drawn_at: nil)
    end
    true
  end

  private

  # Skips names already in, so it's the same whether it runs once or more
  def add_people
    taken = participants.map { |participant| participant.name.downcase }
    names = people.to_s.lines.map(&:squish).compact_blank.uniq(&:downcase)
    names.reject { |name| taken.include?(name.downcase) }.each do |name|
      participants.build(name: name, locale: people_locale)
    end
  end

  def kept_apart
    exclusions.map { |exclusion| [ exclusion.participant, exclusion.other_participant ] }
  end

  def cannot_draw(reason)
    errors.add(:base, reason)
    false
  end
end
