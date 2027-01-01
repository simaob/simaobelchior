# 2026 in review

[simaobelchior.com/2026](https://simaobelchior.com/2026) looks back at a year of git work: how it compares with the years before, how much of it was written with AI, and some of what I built, outside work and at Mindera, with screenshots.

The top of the page plays by itself. The yearly bars, the calendar, the screenshots, the sketches and the two lists of what shipped play once, as they come into view.

Two charts follow the scroll, and go back when you scroll back. The first draws each project as a branch off Kronflow. The second counts through the months with the share of commits written with AI. They're held in place meanwhile if they fit on the screen, and otherwise fill in as they scroll past. While one is held, a hint under it says to keep scrolling, with a bar that fills as the chart plays.

Without JavaScript, when printed, or when the visitor's system asks for less motion, the whole page shows in its finished state.

- `YearInReview` has the numbers, and works out the figures the page quotes.
- `YearInReviewHelper` draws the branches and the sketches.
- `year_review_controller.js` follows the scroll.
- "2026 in review" in `application.scss` has the styles, with the animations' starting states at the end.

The screenshots below were taken for [#270](https://github.com/simaob/simaobelchior/pull/270), which added the page, and again for [#282](https://github.com/simaob/simaobelchior/pull/282) with the numbers for the whole year. [The list of screenshots](screenshots/README.md) has the pull request behind each one.

<img src="screenshots/year-in-review/01-top.png" width="800" alt="2026 in review in big type, four totals and a bar for each week's contributions">

<img src="screenshots/year-in-review/02-years.png" width="800" alt="Days with contributions and contributions in each year since 2012, next to the role held at the time">

<img src="screenshots/year-in-review/03-days.png" width="800" alt="A calendar with a square for each day, darker with more contributions">

<img src="screenshots/year-in-review/05-projects.png" width="800" alt="Projects as branches off a main line, a few at a time until eighteen in November">

<img src="screenshots/year-in-review/06-ai.png" width="800" alt="Commits each month with the share written with AI, halfway through the scroll">

<img src="screenshots/year-in-review/09-side-projects.png" width="800" alt="Side projects: screenshots of three games, then of a feed reader and a finance tracker">

<img src="screenshots/year-in-review/10-kronflow-and-website.png" width="800" alt="Screenshots of Kronflow and this website, each above a list of what shipped in the year">

<img src="screenshots/year-in-review/11-at-work.png" width="800" alt="Work at Mindera: a hand-drawn page summing up AI Insights 2026, then other work projects with small line drawings">

<img src="screenshots/year-in-review/12-closing.png" width="800" alt="The closing words about deciding more, then how the numbers were counted">

| On a phone | Projects, on a phone |
|---|---|
| <img src="screenshots/year-in-review/07-top-phone.png" width="200" alt="The top of the page on a phone"> | <img src="screenshots/year-in-review/08-projects-phone.png" width="200" alt="Projects as branches on a phone"> |

## The screenshots of what I built

They're in `public/images/2026_in_review`, as WebP at 700 and 1400 pixels wide, and they don't change with a new count. None of them shows anything private:

- The games and AI Insights 2026 are from their public pages, with the games' beacons blocked so the visits weren't counted.
- Kronflow's is one of its landing page's screenshots, of a made-up company.
- The finance tracker's is from its demo database of invented data, without its name.
- Go Go Reader's is from a copy of its local database, which only follows public blogs.
- This website's homepage is without its seasonal look.

## Counting again

[`script/count_year_in_review.rb`](../script/count_year_in_review.rb) counts the numbers from the git repositories on this computer and its GitHub profile, and prints them ready to paste into `YearInReview`.

Work at Mindera is on another computer and another GitHub profile, so it comes in an export from there: a folder with these two files, among others.

- `commits.csv`, with every commit of mine, from any repository, one to a row. The script reads the columns `sha`, `repo`, `account`, `date`, `local_time`, `merge`, `duplicate_of`, `claude_coauthored` and `subject`. Rows with `duplicate_of` filled in are copies of a commit in another repository, and are left out.
- `contribution_calendar.csv`, with that profile's contributions on each day: `date` and `contributions`.

Make it again on the work computer once the year is over, put it in `tmp/year-in-review/`, which git ignores, and give its folder as `EXPORT`. The export names private repositories and clients, so it stays out of the repository, and so do the project names the script prints:

```sh
EXPORT=tmp/year-in-review/<folder> ruby script/count_year_in_review.rb ~/Dev me@example.com me@work.example
```

Commits found on both computers count once.

A few sentences on the page are written by hand, such as the one about November and December. The tests compare them with the numbers, so run those after a new count. Then make the picture shown when the page is shared again, as it has the totals on it:

```sh
bin/rails test script/year_in_review_screenshots_test.rb -n test_share_image
```

## Taking the screenshots again

[`script/year_in_review_screenshots_test.rb`](../script/year_in_review_screenshots_test.rb) takes them with headless Chrome against the test database. To refresh these after design changes:

```sh
SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/year-in-review bin/rails test script/year_in_review_screenshots_test.rb -n test_screenshots
```

Without the two options, it saves 2x copies to `tmp/year-in-review-screenshots/`, which aren't committed.

When a pull request retakes them, add its link to their rows in [the list of screenshots](screenshots/README.md).
