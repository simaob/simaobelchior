# The festive look the site wears at the end of the year, on the same days every year, going by
# the date in Lisbon. Christmas runs from 12 to 27 December, then the new year from 28 December to
# 2 January. Every other day has none, and the site looks as usual.
#
# The look is a small tree (or fireworks) after the name in the header, with snow (or confetti)
# falling behind the top of every page and over the photo on the homepage
# (shared/_season_mark.html.erb, the layout, and "Seasons" in application.scss).
module Season
  CHRISTMAS = [ [ 12, 12 ]..[ 12, 27 ] ]
  NEW_YEAR = [ [ 12, 28 ]..[ 12, 31 ], [ 1, 1 ]..[ 1, 2 ] ]

  # "christmas" or "new_year" (so season.christmas? works), or nil
  def self.on(date)
    month_and_day = [ date.month, date.day ]

    if CHRISTMAS.any? { it.cover?(month_and_day) }
      "christmas".inquiry
    elsif NEW_YEAR.any? { it.cover?(month_and_day) }
      "new_year".inquiry
    end
  end
end
