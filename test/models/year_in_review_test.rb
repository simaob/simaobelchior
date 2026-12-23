require "test_helper"

class YearInReviewTest < ActiveSupport::TestCase
  test "there's a number for each day, and they add up to the last year on the chart" do
    this_year = YearInReview::YEARS.last

    assert_equal (YearInReview::FIRST_DAY..YearInReview::LAST_DAY).count, YearInReview::DAILY.size
    assert_equal [ 2026, YearInReview.days, YearInReview.contributions ], [ this_year.year, this_year.days, this_year.contributions ]
  end

  test "commits add up to the same total by month, hour and weekday" do
    assert_equal YearInReview.commits, YearInReview.hours.sum
    assert_equal YearInReview.commits, YearInReview.weekdays.sum
    assert_equal YearInReview::WORK_HOURS.sum, YearInReview::WORK_WEEKDAYS.sum
  end

  test "shares of the commits at work and outside it" do
    stub_const(YearInReview, :WORK_HOURS, [ 1 ] * 10 + [ 6 ] * 8 + [ 0 ] * 6) do
      assert_equal 83, YearInReview.work_in_the_day
    end
    stub_const(YearInReview, :OTHER_WEEKDAYS, [ 1, 1, 1, 1, 1, 2, 3 ]) do
      assert_equal 50, YearInReview.other_at_weekends
    end
  end

  test "Kronflow and the branches make up each month's projects" do
    projects = (1..12).map { |month| 1 + YearInReview.branches.count { month.between?(it.from, it.to) } }

    assert_equal YearInReview::MONTHS.map(&:projects), projects
  end

  test "branches never share a lane, and stay within the chart" do
    lanes = YearInReview.branches.group_by(&:lane)
    room = YearInReviewHelper::REVIEW_CHART_HEIGHT / 2 / YearInReviewHelper::REVIEW_LANE_HEIGHT

    assert_not_includes lanes.keys, 0
    assert_operator lanes.keys.map(&:abs).max, :<, room
    lanes.each_value do |branches|
      branches.each_cons(2) { |one, another| assert_operator one.to, :<, another.from }
    end
  end

  test "the longest run and break are unbroken, and can't be any longer" do
    [ [ YearInReview.longest_run, :positive? ], [ YearInReview.longest_break, :zero? ] ].each do |dates, counts|
      assert dates.all? { YearInReview.contributions_on(it).public_send(counts) }

      either_side = [ dates.first - 1, dates.last + 1 ].filter_map { YearInReview.contributions_on(it) }
      assert either_side.none?(&counts)
    end
  end

  test "the busiest day" do
    assert_equal YearInReview::DAILY.max, YearInReview.contributions_on(YearInReview.busiest_day)
  end

  test "weeks start on Mondays, with the days outside the year left empty" do
    weeks = YearInReview.weeks

    assert_equal 53, weeks.size
    assert weeks.all? { it.size == 7 }
    assert_equal [ nil, nil, nil, Date.new(2026, 1, 1) ], weeks.first.first(4).map(&:date)
    assert_equal [ Date.new(2026, 12, 31), nil ], weeks.last[3, 2].map(&:date)
  end

  test "days are shaded by how many contributions they have" do
    levels = { nil => nil, 0 => 0, 1 => 1, 3 => 1, 4 => 2, 8 => 2, 9 => 3, 17 => 3, 18 => 4, 28 => 4, 29 => 5 }

    levels.each do |contributions, level|
      actual = YearInReview::Day.new(date: Date.new(2026, 1, 1), contributions:).level
      level.nil? ? assert_nil(actual) : assert_equal(level, actual)
    end
  end

  test "roles cover every year on the chart, in order" do
    assert_equal YearInReview::YEARS.size, YearInReview::ROLES.sum(&:span)
    assert_equal YearInReview::ROLES.map(&:from).sort, YearInReview::ROLES.map(&:from)
  end
end
