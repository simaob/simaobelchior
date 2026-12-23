# The order of turns when a family opens its presents together, see SecretSantaRevealsController.
# There are three ways to do it:
#
# - clues: the giver describes who they drew and everyone guesses. Whoever gets the present goes next.
# - guess: someone opens their present and guesses who gave it. Whoever gave it goes next.
# - countdown: everyone hands over their present at once, so there are no turns.
#
# Following the draw from one person to the next comes back to where it started, often before
# everyone has had a turn. The next circle then starts with the first person left, by name.
class SecretSanta::Reveal
  WAYS = %w[clues guess countdown].freeze

  Turn = Data.define(:giver, :recipient, :new_circle)

  # first: the id of whoever goes first. Without it, or if they've left, it's the first by name.
  def initialize(secret_santa, way, first: nil)
    @way = way
    @people = secret_santa.participants.includes(:recipient).to_a
    @first = @people.find { |person| person.id == first.to_i }
  end

  def turns
    @turns ||= @way == "guess" ? turns_by_recipient : turns_by_giver
  end

  private

  def turns_by_giver
    in_circles(@people.index_with(&:recipient)).map do |giver, recipient, new_circle|
      Turn.new(giver:, recipient:, new_circle:)
    end
  end

  def turns_by_recipient
    in_circles(@people.index_by(&:recipient)).map do |recipient, giver, new_circle|
      Turn.new(giver:, recipient:, new_circle:)
    end
  end

  # Each person with whoever comes after them, and whether they start a circle after the first
  def in_circles(following)
    left = [ @first, *@people ].compact.uniq
    order = []
    until left.empty?
      person = left.first
      new_circle = order.any?
      while left.delete(person)
        order << [ person, following[person], new_circle ]
        new_circle = false
        person = following[person]
      end
    end
    order
  end
end
