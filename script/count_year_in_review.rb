# Counts the numbers in YearInReview, for 2026 in review (/2026), and prints them ready to paste:
#
#   ruby script/count_year_in_review.rb ~/Dev me@example.com me@work.example
#
# The first argument is the folder with the git repositories, and the rest are the author emails to
# count. Fetch the repositories first. Days and contributions come from GitHub, using the gh
# command signed in to the profile. UNTIL=2026-12-20 stops the count on an earlier day.
#
# Work on another computer, under another GitHub profile, comes in an export from there, given as
# EXPORT=folder. Its commits.csv has every commit of mine, with the columns read below, its
# contribution_calendar.csv has that profile's contributions on each day, and summary.json its
# email. Commits found here as well count once, and the ones by that email count as at work. See
# docs/year-in-review.md.
#
# Project names only go to the terminal, to check the count by. Some are private, so they aren't
# among the numbers to paste.
require "csv"
require "date"
require "json"
require "open3"
require "time"

ENV["TZ"] = "Europe/Lisbon"

YEAR = 2026
UNTIL = Date.parse(ENV.fetch("UNTIL", "#{YEAR}-12-31"))
REDESIGN = Date.new(YEAR, 10, 1)
ENOUGH_COMMITS = 3 # for a project to count in a month

folder = File.expand_path(ARGV.shift || abort("Which folder has the repositories?"))
emails = ARGV.map(&:downcase)
abort "Which author emails should count?" if emails.empty?

def run(*command)
  output, status = Open3.capture2(*command)
  status.success? ? output.scrub : abort("Failed: #{command.join(" ")}")
end

Commit = Data.define(:sha, :project, :subject, :time, :ai, :work) do
  def date = time.to_date
  def month = time.month
  # A rebased commit keeps its subject and author date
  def copy_key = [ subject, time.strftime("%F %R") ]
end

repositories = Dir.glob("#{folder}/{*,*/*}/.git").select { File.directory?(it) }.map { File.dirname(it) }
project_name = ->(repository) { repository.delete_prefix("#{folder}/") }
export = ENV["EXPORT"]&.then { File.expand_path(it) }
work_email = export && JSON.parse(File.read("#{export}/summary.json")).dig("account", "email").downcase

# With a date alone, git would start from that day at the current time
commits = repositories.flat_map { |repository|
  log = run("git", "-C", repository, "log", "--all", "--no-merges", "--since=#{YEAR}-01-01T00:00:00", "--format=%x1e%H%x1f%ae%x1f%aI%x1f%s%x1f%b")
  log.split("\x1e").drop(1).filter_map do |entry|
    sha, email, time, subject, body = entry.split("\x1f", 5)
    next unless emails.include?(email.downcase)

    Commit.new(sha, project_name.(repository), subject, Time.parse(time).localtime, body.match?(/co-authored-by:\s*claude/i), email.downcase == work_email)
  end
}.select { it.time.year == YEAR && it.date <= UNTIL }
commits = commits.uniq { [ it.project, *it.copy_key ] }

first_days = {}

if export
  rows = CSV.read("#{export}/commits.csv", headers: true)
  # Repositories cloned here go by their name here
  cloned = repositories.to_h { |repository|
    remote = Open3.capture3("git", "-C", repository, "remote", "get-url", "origin").first
    [ remote[%r{github\.com[:/](.+?)(?:\.git)?$}, 1], project_name.(repository) ]
  }
  first_days = rows.group_by { cloned.fetch(it["repo"], it["repo"]) }.transform_values { |all| all.map { it["date"] }.min }

  seen = commits.to_set(&:sha)
  copies = commits.to_set(&:copy_key)
  commits += rows.filter_map { |row|
    # Merges, and copies of a commit in another repository there, are left out
    next if row["merge"] == "True" || !row["duplicate_of"].to_s.empty?
    next if seen.include?(row["sha"])

    Commit.new(row["sha"], cloned.fetch(row["repo"], row["repo"]), row["subject"], Time.parse(row["local_time"]).localtime, row["claude_coauthored"] == "True", row["account"] != "simaob")
  }.select { it.time.year == YEAR && it.date <= UNTIL && !copies.include?(it.copy_key) }
end

projects = commits.group_by(&:project).sort_by { -it.last.size }
by_month = projects.to_h { |project, all| [ project, all.map(&:month).tally ] }
busy_months = by_month.transform_values { |months| (1..12).select { months.fetch(it, 0) >= ENOUGH_COMMITS } }
new_projects = projects.count { |project, _|
  first_day = first_days[project] || run("git", "-C", "#{folder}/#{project}", "log", "--all", "--format=%as").split.min
  first_day.start_with?(YEAR.to_s)
}
website = project_name.(File.expand_path("..", __dir__))

# Contributions on each day of a year up to the last one, on both profiles
contributions = ->(year, last_day) {
  calendar = JSON.parse(run("gh", "api", "graphql", "-f", <<~QUERY.squeeze(" ")))
    query={ viewer { contributionsCollection(from: "#{year}-01-01T00:00:00Z", to: "#{last_day}T23:59:59Z") {
      contributionCalendar { weeks { contributionDays { date contributionCount } } } } } }
  QUERY
  days = calendar.dig("data", "viewer", "contributionsCollection", "contributionCalendar", "weeks")
    .flat_map { it["contributionDays"] }.to_h { [ Date.parse(it["date"]), it["contributionCount"] ] }
  if export
    CSV.foreach("#{export}/contribution_calendar.csv", headers: true) { days[Date.parse(it["date"])] = days.fetch(Date.parse(it["date"]), 0) + it["contributions"].to_i }
  end
  days.select { |date, _| date.year == year && date <= last_day }.sort
}
daily = contributions.(YEAR, UNTIL)
year_before = contributions.(YEAR - 1, Date.new(YEAR - 1, 12, 31))

warn "Commits by project, then in each month:"
projects.each { |project, all| warn format("%5d  %-32s %s", all.size, project, (1..12).map { by_month[project].fetch(it, 0) }.join(" ")) }
warn ""

list = ->(rows) { rows.map { "[ #{it.join(", ")} ]" }.join(", ") }
main, *others = projects.map(&:first)
warn "#{main} has a month with too few commits to be the main line of the chart\n\n" unless busy_months[main] == (1..UNTIL.month).to_a

puts "LAST_DAY = Date.new(#{UNTIL.year}, #{UNTIL.month}, #{UNTIL.day})"
puts "DAILY", daily.group_by { it.first.month }.map { |_, days| "  #{days.map(&:last).join(", ")}," }
puts "YEARS, the last two: #{list.([ year_before, daily ].map.with_index { |days, index| [ YEAR - 1 + index, days.count { it.last.positive? }, days.sum(&:last) ] })}"
puts "PROJECTS = #{projects.size}", "NEW_PROJECTS = #{new_projects}"
puts "KRONFLOW_COMMITS = #{commits.count { it.project == "kronflow" }}"
puts "WEBSITE_COMMITS = #{commits.count { it.project == website && it.date >= REDESIGN }}"
puts "MONTHS = #{list.((1..12).map { |month|
  all = commits.select { it.month == month }
  [ month, all.size, all.count(&:ai), busy_months.count { it.last.include?(month) } ]
})}"
puts "BRANCH_MONTHS = #{list.(others.flat_map { |project|
  busy_months[project].slice_when { |a, b| b > a + 1 }.map { [ it.first, it.last ] }
}.sort)}"
commits.partition(&:work).zip(%w[ WORK OTHER ]).each do |some, name|
  puts "#{name}_HOURS = #{list.([ (0..23).map { |hour| some.count { it.time.hour == hour } } ])}"
  puts "#{name}_WEEKDAYS = #{list.([ (1..7).map { |day| some.count { it.date.cwday == day } } ])}"
end
