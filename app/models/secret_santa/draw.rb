# Decides who buys for whom: everyone gives one present and gets one, nobody draws
# themself, and no pair kept apart draws the other.
#
# That's a perfect matching between givers and the people they buy for, found with
# Kuhn's algorithm: each giver takes someone free, or moves an earlier giver on to
# someone else. Going through people in a random order makes the draw random, and the
# algorithm always finds a draw when the rules allow one, however tight they are.
class SecretSanta::Draw
  # people: anyone, such as participants. kept_apart: pairs of them who won't draw each other.
  def initialize(people, kept_apart = [])
    @people = people
    @kept_apart = kept_apart.flat_map { |one, other| [ [ one, other ], [ other, one ] ] }.to_set
  end

  # Each giver and the person they buy for, or nil when the rules leave no way to draw
  def matches
    @giver_of = {}
    @people.shuffle.each do |giver|
      return unless find_recipient(giver, Set.new)
    end
    @giver_of.invert
  end

  # Mends a draw when someone leaves, changing as few matches as possible. Whoever drew them
  # takes over the person they drew. When the rules don't allow that (it would be themself, or
  # someone they're kept apart from), they swap with one other giver instead. Returns the new
  # matches without the person leaving, or nil when no swap works either.
  def mend(matches, leaving)
    giver = matches.key(leaving)
    recipient = matches[leaving]
    return unless giver && recipient

    matches = matches.except(giver, leaving)
    return matches.merge(giver => recipient) if allowed?(giver, recipient)

    swap = matches.to_a.shuffle.find do |other, their_recipient|
      allowed?(other, recipient) && allowed?(giver, their_recipient)
    end
    return unless swap

    other, their_recipient = swap
    matches.merge(giver => their_recipient, other => recipient)
  end

  private

  # Finds someone for the giver, moving earlier givers on if it has to. Tried holds the
  # people already looked at in this search, so it doesn't go round in circles.
  def find_recipient(giver, tried)
    @people.shuffle.each do |recipient|
      next unless allowed?(giver, recipient) && tried.add?(recipient)

      if !@giver_of.key?(recipient) || find_recipient(@giver_of[recipient], tried)
        @giver_of[recipient] = giver
        return true
      end
    end
    false
  end

  def allowed?(giver, recipient)
    giver != recipient && !@kept_apart.include?([ giver, recipient ])
  end
end
