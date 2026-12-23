# The numbers behind 2026 in review (/2026), counted up to LAST_DAY.
#
# Days and contributions come from the contribution calendars on Simão's two GitHub profiles, his
# own and the one he has used at Mindera since April 2025, added up day by day. They include
# private repositories. The rest comes from the git history of the 51 repositories worked on in the
# year, on both his computers, some of them never pushed anywhere. Copies of a commit count once,
# and times are in Lisbon. A commit counts as written with AI when it has a "Co-Authored-By: Claude"
# line, and as at work when it has his Mindera address.
#
# script/count_year_in_review.rb counts them again, with an export from the work computer. The page
# works out the figures it quotes from the numbers here.
module YearInReview
  FIRST_DAY = Date.new(2026, 1, 1)
  LAST_DAY = Date.new(2026, 12, 20)

  # Contributions on each day from FIRST_DAY to LAST_DAY, a month to a line
  DAILY = [
    7, 0, 5, 1, 15, 3, 6, 18, 8, 5, 4, 8, 12, 12, 27, 1, 17, 0, 15, 3, 12, 20, 5, 0, 8, 0, 1, 0, 0, 3, 0,
    42, 12, 1, 4, 10, 11, 46, 2, 9, 11, 16, 5, 3, 0, 1, 12, 0, 0, 7, 0, 0, 0, 3, 0, 5, 0, 6, 0,
    0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 7, 0, 5, 16, 7, 10, 40, 13, 2, 7, 3, 0, 0, 2, 27, 38, 7, 4, 9, 15, 33,
    8, 35, 17, 10, 10, 7, 1, 11, 15, 12, 17, 14, 16, 0, 0, 10, 8, 16, 13, 24, 19, 2, 5, 1, 0, 14, 0, 0, 0, 10,
    0, 11, 51, 19, 25, 14, 24, 26, 5, 6, 0, 2, 1, 1, 0, 2, 4, 0, 0, 0, 0, 0, 0, 0, 7, 3, 11, 0, 17, 0, 0,
    0, 21, 18, 32, 2, 2, 6, 51, 9, 24, 39, 20, 0, 0, 2, 0, 5, 1, 1, 15, 6, 16, 3, 0, 6, 0, 0, 0, 0, 0,
    2, 18, 29, 0, 0, 2, 1, 3, 4, 3, 1, 0, 2, 0, 1, 13, 3, 0, 16, 3, 0, 41, 51, 0, 0, 0, 1, 4, 2, 1, 11,
    0, 0, 0, 7, 34, 3, 6, 10, 1, 6, 1, 3, 9, 6, 8, 2, 0, 1, 0, 0, 13, 16, 15, 23, 6, 14, 6, 0, 1, 0, 21,
    19, 6, 3, 24, 21, 29, 37, 9, 21, 8, 4, 0, 0, 2, 9, 14, 6, 4, 0, 0, 0, 1, 0, 11, 0, 0, 0, 1, 5, 21,
    8, 2, 10, 1, 29, 6, 2, 20, 10, 8, 20, 12, 1, 2, 15, 2, 7, 8, 0, 0, 9, 0, 0, 0, 0, 0, 7, 1, 3, 20, 0,
    0, 7, 13, 58, 37, 29, 24, 54, 70, 19, 71, 26, 6, 7, 5, 24, 63, 4, 17, 0, 16, 44, 33, 29, 37, 1, 6, 8, 2, 0,
    4, 4, 7, 24, 0, 28, 17, 22, 12, 16, 2, 26, 52, 28, 51, 77, 23, 1, 10, 1
  ].freeze

  # Repositories with a commit of mine in the year, and how many of them began in it
  PROJECTS = 51
  NEW_PROJECTS = 43

  KRONFLOW_COMMITS = 1537
  # On this website since its redesign in October
  WEBSITE_COMMITS = 91

  Year = Data.define(:year, :days, :contributions) do
    def ai? = year >= 2025
    def latest? = year == 2026
  end

  YEARS = [
    [ 2012, 93, 555 ], [ 2013, 175, 1126 ], [ 2014, 143, 1080 ], [ 2015, 128, 599 ], [ 2016, 234, 2102 ],
    [ 2017, 221, 1916 ], [ 2018, 180, 1163 ], [ 2019, 184, 1514 ], [ 2020, 205, 2020 ], [ 2021, 12, 123 ],
    [ 2022, 72, 229 ], [ 2023, 144, 452 ], [ 2024, 175, 558 ], [ 2025, 161, 2008 ], [ 2026, 259, 3471 ]
  ].map { Year.new(*it) }.freeze

  # Main jobs, with how many of the years above each one covers. A change of job within a year is
  # placed halfway through it.
  Role = Data.define(:org, :title, :from, :span)

  ROLES = [
    [ "UNEP-WCMC", "Web Applications Developer, then Analyst Developer", 2012, 2.5 ],
    [ "Vizzuality", "Product Developer, then Senior Project Manager", 2014, 6 ],
    [ "Switch", "Head of Engineering", 2020, 1.5 ],
    [ "SaltPay (now Teya)", "Director of Engineering", 2022, 1 ],
    [ "PlatformE", "CTO", 2023, 2.5 ],
    [ "Mindera", "AI Lead", 2025, 1.5 ]
  ].map { Role.new(*it) }.freeze

  # Projects are the ones with at least three commits in the month
  Month = Data.define(:number, :commits, :with_ai, :projects) do
    def name = Date::MONTHNAMES[number]
    def short_name = Date::ABBR_MONTHNAMES[number]
    def ai_percentage = (100.0 * with_ai / commits).round
  end

  MONTHS = [
    [ 1, 215, 9, 7 ], [ 2, 187, 21, 9 ], [ 3, 269, 146, 6 ], [ 4, 274, 113, 8 ], [ 5, 220, 122, 4 ], [ 6, 252, 129, 4 ],
    [ 7, 187, 67, 6 ], [ 8, 173, 122, 2 ], [ 9, 258, 79, 4 ], [ 10, 202, 129, 7 ], [ 11, 788, 679, 18 ], [ 12, 474, 440, 14 ]
  ].map { Month.new(*it) }.freeze

  # Every other project's stretches of months in a row, counted the same way. Kronflow had commits in
  # every month, so it's the line these branch off. The names stay out of here, as some are private.
  BRANCH_MONTHS = [
    [ 1, 1 ], [ 1, 1 ], [ 1, 1 ], [ 1, 1 ], [ 1, 2 ], [ 1, 7 ], [ 2, 2 ], [ 2, 2 ], [ 2, 2 ], [ 2, 2 ], [ 2, 2 ], [ 2, 4 ],
    [ 3, 3 ], [ 3, 3 ], [ 3, 3 ], [ 4, 4 ], [ 4, 4 ], [ 4, 4 ], [ 4, 4 ], [ 4, 4 ], [ 5, 5 ], [ 5, 5 ], [ 6, 6 ], [ 6, 7 ],
    [ 7, 7 ], [ 7, 7 ], [ 7, 8 ], [ 9, 9 ], [ 9, 10 ], [ 9, 10 ], [ 10, 10 ], [ 10, 10 ], [ 10, 12 ], [ 10, 12 ], [ 11, 11 ], [ 11, 11 ],
    [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ],
    [ 11, 12 ], [ 12, 12 ], [ 12, 12 ], [ 12, 12 ]
  ].freeze

  # Lanes are counted from Kronflow's, with negative ones above it
  Branch = Data.define(:from, :to, :lane)

  # Commits in each hour of the day, from midnight, with my Mindera address and then without
  WORK_HOURS = [ 10, 12, 0, 0, 0, 3, 19, 16, 13, 43, 154, 114, 86, 70, 98, 121, 138, 81, 42, 6, 3, 10, 12, 12 ].freeze
  OTHER_HOURS = [ 181, 95, 33, 5, 0, 14, 62, 150, 116, 77, 78, 69, 33, 78, 134, 151, 140, 100, 51, 38, 65, 224, 306, 236 ].freeze

  # Monday first
  WORK_WEEKDAYS = [ 198, 172, 238, 259, 165, 11, 20 ].freeze
  OTHER_WEEKDAYS = [ 427, 298, 369, 370, 282, 287, 403 ].freeze

  # One day's square on the calendar. Days outside the year have no date, and those still to come
  # when this was counted have no contributions.
  Day = Data.define(:date, :contributions) do
    def level
      case contributions
      when nil then nil
      when 0 then 0
      when ..3 then 1
      when ..8 then 2
      when ..17 then 3
      when ..28 then 4
      else 5
      end
    end
  end

  class << self
    def contributions = DAILY.sum
    def days = DAILY.count(&:positive?)
    def commits = MONTHS.sum(&:commits)
    def commits_with_ai = MONTHS.sum(&:with_ai)

    def percentage_of_commits(number) = (100.0 * number / commits).round

    def hours = WORK_HOURS.zip(OTHER_HOURS).map(&:sum)
    def weekdays = WORK_WEEKDAYS.zip(OTHER_WEEKDAYS).map(&:sum)
    def busiest_hour = hours.index(hours.max)

    # At work, from 10 am until 6 pm, and on weekdays
    def work_in_the_day = percentage(WORK_HOURS[10..17].sum, of: WORK_HOURS.sum)
    def work_on_weekdays = percentage(WORK_WEEKDAYS.first(5).sum, of: WORK_WEEKDAYS.sum)

    # Outside work, from 9 pm until 3 am, and at weekends
    def other_late = percentage(OTHER_HOURS[21..].sum + OTHER_HOURS[..2].sum, of: OTHER_HOURS.sum)
    def other_at_weekends = percentage(OTHER_WEEKDAYS.last(2).sum, of: OTHER_WEEKDAYS.sum)
    def busiest_day = FIRST_DAY + DAILY.index(DAILY.max)

    # The most days in a row with contributions, and without
    def longest_run = longest_stretch(&:positive?)
    def longest_break = longest_stretch(&:zero?)

    def contributions_on(date)
      DAILY[(date - FIRST_DAY).to_i] if date.between?(FIRST_DAY, LAST_DAY)
    end

    # The year in weeks of seven days, starting on Mondays
    def weeks
      (FIRST_DAY.beginning_of_week..FIRST_DAY.end_of_year.end_of_week).map { |date|
        Day.new(date: (date if date.year == FIRST_DAY.year), contributions: contributions_on(date))
      }.each_slice(7).to_a
    end

    # Each branch takes the free lane nearest Kronflow's, longest first, so short ones end up outside
    def branches
      busy_until = Hash.new(0)
      nearest_first = (1..BRANCH_MONTHS.size).flat_map { [ it, -it ] }

      BRANCH_MONTHS.sort_by { |from, to| [ from, -to ] }.map do |from, to|
        lane = nearest_first.find { busy_until[it] < from }
        busy_until[lane] = to
        Branch.new(from:, to:, lane:)
      end
    end

    private

    def percentage(number, of:) = (100.0 * number / of).round

    def longest_stretch(&counts)
      dates = (FIRST_DAY..LAST_DAY).zip(DAILY).slice_when { |a, b| counts.(a.last) != counts.(b.last) }
      stretch = dates.select { counts.(it.first.last) }.max_by(&:size)
      stretch.first.first..stretch.last.first
    end
  end
end
