# Drawings for 2026 in review: the projects as branches, and a small sketch for each problem.
# Screen readers skip them.
module YearInReviewHelper
  # Lines on a 48x48 grid, in the order they're drawn
  REVIEW_SKETCHES = {
    slides: [ "M5 7H43V32H5Z", "M24 32V39", "M15 44L24 39L33 44", "M12 25L19 18L25 23L35 13" ],
    gamepad: [ "M15 15H33C39.5 15 43.5 21 43.5 29C43.5 35.5 39.5 37.5 36.5 35.5L31 31H17L11.5 35.5C8.5 37.5 4.5 35.5 4.5 29C4.5 21 8.5 15 15 15Z", "M14 20V28", "M10 24H18", "M32.6 21.5A1.6 1.6 0 1 1 29.4 21.5A1.6 1.6 0 1 1 32.6 21.5Z", "M37.1 26.5A1.6 1.6 0 1 1 33.9 26.5A1.6 1.6 0 1 1 37.1 26.5Z" ],
    wallet: [ "M7 15H39C40.7 15 42 16.3 42 18V38C42 39.7 40.7 41 39 41H10C8.3 41 7 39.7 7 38Z", "M7 15L30 8L33 15", "M42 23H34C32.3 23 31 24.3 31 26S32.3 29 34 29H42", "M35 26V26.1" ],
    columns: [ "M5 17L24 6L43 17Z", "M12 21V36", "M20 21V36", "M28 21V36", "M36 21V36", "M8 36H40", "M5 41H43" ],
    people: [ "M17 21C20.3 21 23 18.3 23 15S20.3 9 17 9S11 11.7 11 15S13.7 21 17 21Z", "M5 41C5 32 10 27 17 27S29 32 29 41", "M33 22C35.8 22 38 19.8 38 17S35.8 12 33 12S28 14.2 28 17S30.2 22 33 22Z", "M32 28C38.5 28 43 32.5 43 40" ]
  }.freeze

  REVIEW_MONTH_WIDTH = 100
  REVIEW_LANE_HEIGHT = 20
  REVIEW_CHART_HEIGHT = 400

  # A screenshot in public/images/2026_in_review, made 700 and 1400 pixels wide
  def review_screenshot(name, alt:, sizes:, height: 875)
    path = "/images/2026_in_review/#{name}"
    image_tag "#{path}_700.webp", srcset: { "#{path}_700.webp" => "700w", "#{path}_1400.webp" => "1400w" }, sizes:,
      width: 1400, height:, alt:, loading: "lazy", decoding: "async", class: "review-shot__image"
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
