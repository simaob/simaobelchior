# The numbers behind 2026 in review (/2026), counted up to LAST_DAY.
#
# Days and contributions come from the contribution calendar on Simão's GitHub profile, which
# includes private repositories. The rest comes from the git history of the 25 repositories worked
# on in the year, with copies of a commit on rebased branches counted once and times in Lisbon. A
# commit counts as written with AI when it has a "Co-Authored-By: Claude" line.
#
# script/count_year_in_review.rb counts them again. The page works out the figures it quotes from
# the numbers here.
module YearInReview
  FIRST_DAY = Date.new(2026, 1, 1)
  LAST_DAY = Date.new(2026, 12, 20)

  # Contributions on each day from FIRST_DAY to LAST_DAY, a month to a line
  DAILY = [
    7, 0, 5, 1, 15, 2, 5, 16, 7, 5, 4, 1, 11, 9, 27, 0, 17, 0, 14, 2, 11, 19, 5, 0, 8, 0, 0, 0, 0, 3, 0,
    42, 12, 0, 0, 8, 11, 46, 2, 0, 0, 1, 4, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0,
    0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 7, 0, 5, 16, 7, 7, 40, 13, 2, 0, 3, 0, 0, 2, 17, 24, 5, 4, 9, 14, 15,
    6, 35, 17, 10, 10, 7, 0, 10, 3, 4, 17, 14, 16, 0, 0, 10, 8, 16, 13, 24, 19, 2, 3, 1, 0, 14, 0, 0, 0, 1,
    0, 11, 51, 19, 25, 14, 24, 26, 5, 0, 0, 1, 1, 1, 0, 2, 4, 0, 0, 0, 0, 0, 0, 0, 7, 3, 11, 0, 17, 0, 0,
    0, 21, 8, 32, 1, 2, 6, 51, 7, 24, 39, 20, 0, 0, 2, 0, 5, 1, 1, 15, 6, 16, 3, 0, 6, 0, 0, 0, 0, 0,
    1, 1, 0, 0, 0, 0, 0, 3, 4, 3, 1, 0, 2, 0, 1, 13, 3, 0, 14, 3, 0, 29, 19, 0, 0, 0, 1, 0, 1, 0, 11,
    0, 0, 0, 7, 20, 3, 6, 10, 1, 6, 1, 3, 9, 6, 8, 2, 0, 1, 0, 0, 13, 16, 15, 23, 6, 14, 6, 0, 1, 0, 21,
    19, 6, 3, 24, 21, 29, 37, 9, 20, 7, 4, 0, 0, 2, 9, 14, 6, 4, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 5, 10,
    8, 0, 10, 1, 29, 5, 0, 12, 9, 8, 20, 12, 0, 1, 15, 2, 7, 8, 0, 0, 1, 0, 0, 0, 0, 0, 7, 1, 3, 20, 0,
    0, 7, 7, 2, 14, 11, 20, 49, 49, 14, 29, 0, 2, 7, 5, 21, 52, 4, 17, 0, 16, 44, 26, 29, 37, 1, 6, 8, 2, 0,
    4, 4, 7, 24, 0, 28, 17, 22, 12, 16, 2, 26, 52, 28, 37, 75, 12, 1, 10, 1
  ].freeze

  # Repositories with a commit of mine in the year, and how many of them began in it
  PROJECTS = 25
  NEW_PROJECTS = 20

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
    [ 2022, 72, 229 ], [ 2023, 144, 452 ], [ 2024, 175, 558 ], [ 2025, 146, 1658 ], [ 2026, 235, 2839 ]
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
    [ 1, 160, 9, 4 ], [ 2, 113, 19, 5 ], [ 3, 185, 113, 2 ], [ 4, 217, 88, 2 ], [ 5, 193, 106, 1 ], [ 6, 226, 121, 1 ],
    [ 7, 96, 56, 3 ], [ 8, 172, 122, 2 ], [ 9, 180, 78, 1 ], [ 10, 149, 109, 3 ], [ 11, 411, 307, 15 ], [ 12, 297, 263, 11 ]
  ].map { Month.new(*it) }.freeze

  # Every other project's stretches of months in a row, counted the same way. Kronflow had commits in
  # every month, so it's the line these branch off. The names stay out of here, as some are private.
  BRANCH_MONTHS = [
    [ 1, 1 ], [ 1, 1 ], [ 1, 2 ], [ 2, 2 ], [ 2, 2 ], [ 2, 2 ], [ 3, 3 ], [ 4, 4 ], [ 7, 7 ], [ 7, 8 ], [ 10, 10 ], [ 10, 12 ],
    [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 11 ], [ 11, 11 ],
    [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 11, 12 ], [ 12, 12 ], [ 12, 12 ]
  ].freeze

  # Lanes are counted from Kronflow's, with negative ones above it
  Branch = Data.define(:from, :to, :lane)

  # Commits in each hour of the day, from midnight
  HOURS = [ 183, 95, 33, 5, 0, 14, 62, 150, 116, 73, 71, 50, 28, 79, 130, 150, 140, 100, 51, 38, 65, 224, 306, 236 ].freeze

  # Monday first
  WEEKDAYS = [ 422, 310, 368, 370, 239, 287, 403 ].freeze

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

    # From 9 pm until 3 am
    def late_commits = HOURS[21..].sum + HOURS[..2].sum
    def weekend_commits = WEEKDAYS.last(2).sum
    def busiest_hour = HOURS.index(HOURS.max)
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

    def longest_stretch(&counts)
      dates = (FIRST_DAY..LAST_DAY).zip(DAILY).slice_when { |a, b| counts.(a.last) != counts.(b.last) }
      stretch = dates.select { counts.(it.first.last) }.max_by(&:size)
      stretch.first.first..stretch.last.first
    end
  end
end
