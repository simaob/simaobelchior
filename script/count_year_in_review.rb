# Counts the numbers in YearInReview, for 2026 in review (/2026), and prints them ready to paste:
#
#   ruby script/count_year_in_review.rb ~/Dev me@example.com me@work.example
#
# The first argument is the folder with the git repositories, and the rest are the author emails to
# count. Fetch the repositories first. Days and contributions come from GitHub, using the gh
# command signed in to the profile. UNTIL=2026-12-20 stops the count on an earlier day.
#
# Project names only go to the terminal, to check the count by. Some are private, so they aren't
# among the numbers to paste.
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

Commit = Data.define(:project, :subject, :time, :ai) do
  def date = time.to_date
  def month = time.month
end

repositories = Dir.glob("#{folder}/{*,*/*}/.git").select { File.directory?(it) }.map { File.dirname(it) }

# With a date alone, git would start from that day at the current time
commits = repositories.flat_map { |repository|
  log = run("git", "-C", repository, "log", "--all", "--no-merges", "--since=#{YEAR}-01-01T00:00:00", "--format=%x1e%ae%x1f%aI%x1f%s%x1f%b")
  log.split("\x1e").drop(1).filter_map do |entry|
    email, time, subject, body = entry.split("\x1f", 4)
    next unless emails.include?(email.downcase)

    Commit.new(repository.delete_prefix("#{folder}/"), subject, Time.parse(time).localtime, body.match?(/co-authored-by:\s*claude/i))
  end
}.select { it.time.year == YEAR && it.date <= UNTIL }
# A rebased commit keeps its subject and author date
commits = commits.uniq { [ it.project, it.subject, it.time.strftime("%F %R") ] }

projects = commits.group_by(&:project).sort_by { -it.last.size }
by_month = projects.to_h { |project, all| [ project, all.map(&:month).tally ] }
busy_months = by_month.transform_values { |months| (1..12).select { months.fetch(it, 0) >= ENOUGH_COMMITS } }
new_projects = projects.count { |project, _| run("git", "-C", "#{folder}/#{project}", "log", "--all", "--format=%as").split.min.start_with?(YEAR.to_s) }
website = File.expand_path("..", __dir__).delete_prefix("#{folder}/")

calendar = JSON.parse(run("gh", "api", "graphql", "-f", <<~QUERY.squeeze(" ")))
  query={ viewer { contributionsCollection(from: "#{YEAR}-01-01T00:00:00Z", to: "#{UNTIL}T23:59:59Z") {
    contributionCalendar { weeks { contributionDays { date contributionCount } } } } } }
QUERY
daily = calendar.dig("data", "viewer", "contributionsCollection", "contributionCalendar", "weeks")
  .flat_map { it["contributionDays"] }.map { [ Date.parse(it["date"]), it["contributionCount"] ] }
  .select { |date, _| date.year == YEAR && date <= UNTIL }

warn "Commits by project, then in each month:"
projects.each { |project, all| warn format("%5d  %-32s %s", all.size, project, (1..12).map { by_month[project].fetch(it, 0) }.join(" ")) }
warn ""

list = ->(rows) { rows.map { "[ #{it.join(", ")} ]" }.join(", ") }
main, *others = projects.map(&:first)
warn "#{main} has a month with too few commits to be the main line of the chart\n\n" unless busy_months[main] == (1..UNTIL.month).to_a

puts "LAST_DAY = Date.new(#{UNTIL.year}, #{UNTIL.month}, #{UNTIL.day})"
puts "DAILY", daily.group_by { it.first.month }.map { |_, days| "  #{days.map(&:last).join(", ")}," }
puts "YEARS, the last one: [ #{YEAR}, #{daily.count { it.last.positive? }}, #{daily.sum(&:last)} ]"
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
puts "HOURS = #{list.([ (0..23).map { |hour| commits.count { it.time.hour == hour } } ])}"
puts "WEEKDAYS = #{list.([ (1..7).map { |day| commits.count { it.date.cwday == day } } ])}"
