module Admin::GamesHelper
  def game_share(rate)
    number_to_percentage(rate * 100, precision: 0) if rate
  end

  # Medians of an even count can land on a half
  def format_moves(moves)
    return nil if moves.nil?

    moves == moves.to_i ? moves.to_i.to_s : number_with_precision(moves, precision: 1)
  end

  # 45 min, 1 h 20 min
  def format_minutes(minutes)
    return nil if minutes.nil?

    hours, rest = minutes.round.divmod(60)
    hours.zero? ? "#{rest} min" : [ "#{hours} h", ("#{rest} min" unless rest.zero?) ].compact.join(" ")
  end

  def format_hours(hours)
    return nil if hours.nil?

    hours < 1 ? format_minutes(hours * 60) : "#{format_moves(hours.round(1))} h"
  end

  def format_days(days)
    return nil if days.nil?

    pluralize(format_moves(days.round(1)), "day")
  end
end
