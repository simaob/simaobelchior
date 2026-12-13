# How people get on with each level of each game over a period, from GameEvents: how
# many play it, how many finish, how many give up, and how well the finishers do.
# Players are counted like visits, once a day, so someone who comes back tomorrow
# counts again. For the admin's Games page.
#
# The games decide what they send. These numbers read the "started", "finished" and
# "left" events, and "moves", "par", "stars" and "hints" in their details. A "left"
# event with "after_finish" set is someone leaving a level they'd already finished.
# Words in "started" details are choices, like the kid played as in Palminho, and
# each game shows how often each one was picked.
#
# Idle games, like Smitch, play in chapters over several days, so they send each
# chapter as a level, with the "minutes", "played_minutes", "sessions" and "days" a
# finished one took. They also send "returned" when someone comes back to a game
# they'd started, with which "session" it is, the "away_hours" and the "days" since
# they started. The game works these out from its own save: nothing says who it is.
class GameStats
  Level = Data.define(:name, :players, :finishers, :gave_up, :finishes, :median_moves, :par, :three_stars, :stars,
    :hints, :median_minutes, :median_played_minutes, :median_sessions, :median_days) do
    def finish_rate
      players.zero? ? nil : finishers.fdiv(players)
    end

    def three_star_rate
      finishes.zero? ? nil : three_stars.fdiv(finishes)
    end

    def hints_per_finish
      finishes.zero? || hints.nil? ? nil : hints.fdiv(finishes)
    end
  end

  # choices: { "kid" => [ [ "tiago", 0.5 ], [ "ines", 0.3 ], ... ] }, as a share of
  # level starts, most picked first
  # players: who came back, counted once a day like everyone else, and share: of the game's players
  Returns = Data.define(:count, :players, :share, :median_away_hours, :median_session, :median_days)

  Game = Data.define(:slug, :players, :finishes, :levels, :choices, :returns) do
    def title
      slug.tr("-", " ").titleize
    end

    def stars?
      levels.any?(&:stars)
    end

    # Idle games send how long a chapter took
    def timed?
      levels.any?(&:median_minutes)
    end

    # Not every game counts moves or gives hints
    def moves?
      levels.any? { |level| level.median_moves || level.par }
    end

    def hints?
      levels.any?(&:hints)
    end
  end

  Row = Data.define(:game, :level, :name, :visitor, :data)

  attr_reader :period

  def initialize(period: nil)
    @period = VisitStats::PERIODS.key?(period) ? period : VisitStats::DEFAULTS[:period]
  end

  # Same periods as the Visits page. All time starts at the first event, not the first
  # page view, so events from before any visit was counted aren't left out.
  def days
    @days ||= if period == "all"
      (GameEvent.minimum(:occurred_on) || Date.current)..Date.current
    else
      VisitStats.new(period: period, site: "games").days
    end
  end

  def games
    @games ||= rows.group_by(&:game).sort.map { |slug, game_rows| game_for(slug, game_rows) }
  end

  private

  def rows
    GameEvent.where(occurred_on: days).pluck(:game, :level, :name, :visitor_hash, :data).map do |game, level, name, visitor, data|
      Row.new(game: game, level: level, name: name, visitor: visitor, data: data.is_a?(Hash) ? data : {})
    end
  end

  def game_for(slug, game_rows)
    levels = game_rows.select(&:level).group_by(&:level).map { |name, level_rows| level_for(name, level_rows) }
    players = game_rows.map(&:visitor).uniq.size
    Game.new(
      slug: slug,
      players: players,
      finishes: game_rows.count { |row| row.name == "finished" },
      levels: levels.sort_by { |level| natural_order(level.name) },
      choices: choices_for(game_rows.select { |row| row.name == "started" }),
      returns: returns_for(game_rows.select { |row| row.name == "returned" }, players)
    )
  end

  def returns_for(returned, players)
    return nil if returned.empty?

    returners = returned.map(&:visitor).uniq.size
    Returns.new(
      count: returned.size,
      players: returners,
      share: returners.fdiv(players),
      median_away_hours: median(numbers(returned, "away_hours")),
      median_session: median(numbers(returned, "session")),
      median_days: median(numbers(returned, "days"))
    )
  end

  def choices_for(starts)
    picks = starts.flat_map { |row| row.data.select { |_, value| value.is_a?(String) }.to_a }
    picks.group_by(&:first).transform_values do |pairs|
      pairs.map(&:last).tally.sort_by { |value, count| [ -count, value ] }.map { |value, count| [ value, count.fdiv(pairs.size) ] }
    end
  end

  def level_for(name, level_rows)
    finished = level_rows.select { |row| row.name == "finished" }
    finishers = finished.map(&:visitor).uniq
    quitters = level_rows.select { |row| row.name == "left" && !row.data["after_finish"] }.map(&:visitor).uniq - finishers

    Level.new(
      name: name,
      players: level_rows.map(&:visitor).uniq.size,
      finishers: finishers.size,
      gave_up: quitters.size,
      finishes: finished.size,
      median_moves: median(numbers(finished, "moves")),
      par: numbers(level_rows, "par").max,
      three_stars: finished.count { |row| row.data["stars"] == 3 },
      stars: finished.any? { |row| row.data.key?("stars") },
      hints: numbers(finished, "hints").presence&.sum,
      median_minutes: median(numbers(finished, "minutes")),
      median_played_minutes: median(numbers(finished, "played_minutes")),
      median_sessions: median(numbers(finished, "sessions")),
      median_days: median(numbers(finished, "days"))
    )
  end

  def numbers(rows, key)
    rows.map { |row| row.data[key] }.grep(Numeric)
  end

  def median(values)
    return nil if values.empty?

    sorted = values.sort
    middle = sorted.size / 2
    sorted.size.odd? ? sorted[middle] : (sorted[middle - 1] + sorted[middle]).fdiv(2)
  end

  # "1-10" after "1-9", not after "1-1"
  def natural_order(name)
    name.scan(/\d+|\D+/).map { |part| part.match?(/\A\d+\z/) ? [ 0, part.to_i ] : [ 1, part ] }
  end
end
