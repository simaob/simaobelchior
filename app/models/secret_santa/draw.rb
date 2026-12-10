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
