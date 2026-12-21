# Drawings for 2026 in review: the branch leading to each heading, the project branches chart, and
# a small sketch for each problem. They're all decoration, so screen readers skip them.
module YearInReviewHelper
  # Lines on a 48x48 grid, in the order they're drawn
  REVIEW_SKETCHES = {
    clock: [ "M24 6C34 5.6 42.4 13.6 42 24.2C41.7 34.3 33.8 42.3 23.7 42C13.6 41.7 5.7 33.8 6 23.7C6.3 13.9 14.2 6.2 24 6Z", "M24 14V24.5L31 29" ],
    map: [ "M6 12L18 7L30 12L42 7V36L30 41L18 36L6 41Z", "M18 7V36", "M30 12V41", "M10 30C13 23 20 28 24 22S33 23 37 16" ],
    statement: [ "M11 5H31L38 12V43H11Z", "M31 5V12H38", "M17 14H25", "M18 36V28", "M24.5 36V21", "M31 36V25" ],
    book: [ "M24 13C19 8 11 8 5 10V38C11 36 19 36 24 41C29 36 37 36 43 38V10C37 8 29 8 24 13Z", "M24 13V41", "M11 18C14 17 17 17.5 19 19", "M11 25C14 24 17 24.5 19 26", "M29 19C31 17.5 34 17 37 18" ],
    servers: [ "M8 6H40V18H8Z", "M8 23H40V35H8Z", "M14 12H16", "M23 12H34", "M14 29H16", "M23 29H34", "M24 35V42", "M14 42H34" ],
    phone: [ "M15 4H33C34.7 4 36 5.3 36 7V41C36 42.7 34.7 44 33 44H15C13.3 44 12 42.7 12 41V7C12 5.3 13.3 4 15 4Z", "M21 38.5H27", "M24 29C19 25.5 17 23 17 20.5C17 16.5 22 16 24 19.5C26 16 31 16.5 31 20.5C31 23 29 25.5 24 29Z" ],
    backpack: [ "M12 21C12 12 17 9 24 9S36 12 36 21V42H12Z", "M19 9V7C19 4 29 4 29 7V9", "M17 42V29H31V42", "M18 20H30", "M12 27H7V38H12", "M36 27H41V38H36" ],
    blocks: [ "M7 24H23V39H7Z", "M25 24H41V39H25Z", "M16 8H32V22H16Z", "M20 13H28", "M11 29H19" ],
    terminal: [ "M5 9H43V39H5Z", "M5 16H43", "M12 23L17 27.5L12 32", "M21 33H30" ],
    present: [ "M7 19H41V26H7Z", "M10 26H38V43H10Z", "M24 19V43", "M24 19C16 19 12 15 14 11S23 10 24 19Z", "M24 19C25 10 32 7 34 11S32 19 24 19Z" ]
  }.freeze

  REVIEW_MONTH_WIDTH = 100
  REVIEW_LANE_HEIGHT = 24
  REVIEW_CHART_HEIGHT = 384

  # A section's title, with a branch leading to it from the line down the page
  def review_heading(text, id:)
    tag.div(class: "review-heading", data: { year_review_target: "stop" }) do
      safe_join([
        tag.svg(viewBox: "0 0 48 56", width: 48, height: 56, class: "review-heading__branch", aria: { hidden: true }) do
          safe_join([ review_stroke("M2 0C2 32 10 40 40 40"), tag.circle(cx: 41, cy: 40, r: 6) ])
        end,
        tag.h2(text, id: id, class: "review-title")
      ])
    end
  end

  def review_sketch(name)
    tag.svg(viewBox: "0 0 48 48", width: 64, height: 64, class: "review-sketch", aria: { hidden: true }) do
      safe_join(REVIEW_SKETCHES.fetch(name).map.with_index { |d, index| review_stroke(d, style: "--i: #{index}") })
    end
  end

  # Kronflow is the line through the middle. Every other project leaves it in the first month of a
  # stretch of work and joins it again in the last, or carries on to the edge if that's December.
  def review_branches_chart
    width = 12 * REVIEW_MONTH_WIDTH
    middle = REVIEW_CHART_HEIGHT / 2

    tag.svg(viewBox: "0 0 #{width} #{REVIEW_CHART_HEIGHT}", preserveAspectRatio: "none", aria: { hidden: true }) do
      safe_join([
        *YearInReview.branches.map { tag.path(d: review_branch_path(it, middle), class: "tone-#{it.lane.abs % 3}") },
        tag.path(d: "M0 #{middle}H#{width}", class: "is-main")
      ])
    end
  end

  # "6 to 20 December", or "28 November to 3 December"
  def review_dates(range)
    from, to = range.minmax
    "#{from.strftime(from.month == to.month ? "%-d" : "%-d %B")} to #{to.strftime("%-d %B")}"
  end

  def review_hour(hour)
    "#{(hour % 12).nonzero? || 12} #{hour < 12 ? "am" : "pm"}"
  end

  private

  # With a length of 1, any line can be drawn with the same dash
  def review_stroke(d, **) = tag.path(d: d, pathLength: 1, **)

  def review_branch_path(branch, middle)
    start = (branch.from - 1) * REVIEW_MONTH_WIDTH
    finish = branch.to * REVIEW_MONTH_WIDTH
    y = middle + branch.lane * REVIEW_LANE_HEIGHT

    out = "M#{start} #{middle}C#{start + 28} #{middle} #{start + 16} #{y} #{start + 46} #{y}"
    return "#{out}H#{finish}" if branch.to == 12

    "#{out}H#{finish - 46}C#{finish - 16} #{y} #{finish - 28} #{middle} #{finish} #{middle}"
  end
end
