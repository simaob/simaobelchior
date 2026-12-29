require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get root_path
    assert_response :success
    assert_select "h1", "I build products that help people do their work."
    assert_select "#contact a[href=?]", "mailto:mailme@simaobelchior.com", text: "mailme@simaobelchior.com"
    assert_select "img.home-hero__photo[alt]"
    assert_select "a[href*='x.com']", count: 0
    assert_select ".topic-card a[href=?]", year_in_review_path, text: "looked back at what I built with them in 2026"
    assert_select "meta[name=description][content=?]", "Software engineer from Porto who builds tools that help people do their work. Now AI Lead at Mindera and founder of Kronflow."
  end

  test "links to the admin only when logged in" do
    get root_path
    assert_select ".site-nav a[href=?]", admin_root_path, count: 0

    post login_path, params: { email: "user1@example.com", password: "password" }
    get root_path
    assert_select ".site-nav a[href=?]", admin_root_path, text: "Admin"
  end

  test "home should link to past companies, with Switch pointing at Teya" do
    get root_path
    assert_select ".org-list a[href=?]", "https://mindera.com", text: "Mindera"
    assert_select ".org-list li", text: /Switch\s*now part of Teya/ do
      assert_select "a[href=?]", "https://www.teya.com", text: "Switch"
    end
  end

  test "should link to favicons that exist" do
    get root_path
    %w[/favicon.ico /favicon.svg /apple-touch-icon.png].each do |path|
      assert_select "link[href=?]", path
      assert Rails.public_path.join(path.delete_prefix("/")).exist?, "#{path} is missing"
    end
  end

  test "home ends with the dark footer and its links, without asking to work together again" do
    get root_path
    assert_select ".site-footer--dark" do
      assert_select ".site-footer__cta", count: 0
      assert_select ".site-footer__links a[href=?]", blogroll_path, text: "Blogroll"
    end
    assert_select "#contact a[href=?]", "mailto:mailme@simaobelchior.com"
    assert_select "#contact a[href=?]", "https://github.com/simaob", count: 0
  end

  test "both footers say how visits are counted" do
    [ root_path, about_path ].each do |path|
      get path
      assert_select ".site-footer .site-footer__note", "I count visits without cookies and don't store IP addresses."
    end
  end

  test "should get about" do
    get about_path
    assert_response :success
    assert_select "h1", "The longer story."
    assert_select "meta[name=description][content=?]", "Software engineer from Porto who builds tools that help people do their work. Now AI Lead at Mindera and founder of Kronflow."
    assert_select ".chapter", 5
    assert_select ".chapter__lesson", count: 5
    assert_select ".chapter__lesson", text: /\[/, count: 0
    assert_select ".site-nav a[aria-current=page]", text: "About"
  end

  test "about should use the call-to-action footer" do
    get about_path
    assert_select ".site-footer__cta a[href=?]", root_path(anchor: "contact")
  end

  test "links to GitHub Sponsors from the games page and the footer, not the homepage" do
    sponsor_url = "https://github.com/sponsors/simaob?frequency=one-time"

    get root_path
    assert_select "a[href=?]", sponsor_url, count: 0

    get about_path
    assert_select ".site-footer--dark a[href=?]", sponsor_url, text: "Buy me a coffee"

    get games_path
    assert_select ".games-note a[href=?]", sponsor_url, text: "buy me a coffee" do
      assert_select "svg.sponsor-heart[aria-hidden=true]"
    end
  end

  test "should get games" do
    get games_path
    assert_response :success
    assert_select "h1", "Games I've made."
    assert_select "title", /Games/
    assert_select ".topic-card", 4
    assert_select ".topic-card a[href=?]", "https://games.simaobelchior.com/palminho/"
    assert_select ".topic-card a[href=?]", "https://games.simaobelchior.com/behaving-in-public/"
    assert_select ".topic-card a[href=?]", "https://games.simaobelchior.com/building-blobs/", text: "Play Building Blobs ↗"
    assert_select ".topic-card a[href=?]", "https://games.simaobelchior.com/smitch/", text: "Play Smitch ↗"
    assert_equal [ "Smitch_", "Building Blobs", "Behaving in Public", "Palminho e a Mochila Maluca" ], css_select(".topic-card__title").map(&:text)
    assert_select ".topic-card__title a[href=?]", "https://games.simaobelchior.com/smitch/", text: "Smitch_"
    assert_select ".topic-card:first-child time.topic-card__date[datetime=?]", "2026-12-13", text: "13 December 2026"
    assert_select ".topic-card:last-child time.topic-card__date[datetime=?]", "2026-11-09", text: "9 November 2026"
    assert_select ".game-card__shot[tabindex='-1'][aria-hidden=true] img[alt=''][loading=lazy]", 4
    assert_select ".game-card:first-child a[href=?] img[src=?]", "https://games.simaobelchior.com/smitch/", "https://games.simaobelchior.com/smitch/share.png"
    assert_select ".topic-card a[href=?]", "https://palmoemeio.com.pt/", text: "Colégio Palmo e Meio"
    assert_select ".topic-card", text: /throwback to a Flash urinal game/
    assert_select ".site-nav a[aria-current=page]", text: "Games"
  end

  test "has a tree and snow until 27 December, then fireworks and confetti until 2 January" do
    travel_to Time.zone.local(2026, 12, 27, 23, 59)
    get root_path
    assert_select "body.season-christmas"
    assert_select ".site-brand", text: "Simão Belchior" do
      assert_select "svg.season-mark--tree[aria-hidden=true]"
    end
    assert_select ".season-sky[aria-hidden=true]"

    travel_to Time.zone.local(2026, 12, 28)
    get about_path
    assert_select "body.season-new-year"
    assert_select ".site-brand svg.season-mark--fireworks[aria-hidden=true]"
    assert_select ".season-sky[aria-hidden=true]"

    travel_to Time.zone.local(2027, 1, 3)
    get root_path
    assert_select "body[class*=season]", count: 0
    assert_select ".site-brand", text: "Simão Belchior" do
      assert_select "svg", count: 0
    end
    assert_select ".season-sky", count: 0
  end

  test "games should use the call-to-action footer" do
    get games_path
    assert_select ".site-footer__cta a[href=?]", root_path(anchor: "contact")
  end

  test "should get 2026 in review, complete before any JavaScript runs" do
    get year_in_review_path
    assert_response :success
    assert_equal "/2026", year_in_review_path
    assert_select "title", "2026 in review - Simão Belchior"
    assert_select "h1 .visually-hidden", "2026"
    assert_select ".is-animated, .is-pinned", count: 0
    totals = [ YearInReview.contributions, YearInReview.days, YearInReview::PROJECTS, YearInReview::NEW_PROJECTS ]
    assert_equal totals, css_select(".review-hero__stats dd").map { it.text.delete(",").to_i }
    assert_select ".review-year[data-year-review-target=scene]", 15
    assert_select ".review-year--ai .review-year__name", 2
    assert_select ".review-role", 6
    assert_select ".review-calendar__days i[title]", YearInReview::DAILY.size
    assert_select ".review h2.review-title[id]", 10
    assert_equal [ "Small and quick to test", "Ones I keep building" ], css_select(".review-shots__group").map(&:text)
    assert_select ".review-shot figcaption", 6
    assert_select ".review-shot--band img", 2
    assert_select ".review-shot a[href=?]", "https://mindera.com/events/ai-insights-2026/summary", text: "AI Insights 2026"
    assert_select ".review-shot figcaption", /\AA finance tracker .*invented data/
    assert_select ".review-problems li svg.review-sketch[aria-hidden=true]", 5
    assert_select ".review-branches path", YearInReview.branches.size + 1
    assert_select ".review-ai__share [data-year-review-target=share]", "#{YearInReview::MONTHS.last.ai_percentage}%"
    assert_select ".review-ai__share [data-year-review-target=shareMonth]", "December"
    # Times of day are left out on purpose
    assert_select ".review-hours", count: 0
    assert_select "#review-closing", "AI lets us do more, if we can decide more"
    assert_select ".review-more a[href=?]", article_path("what-ai-changed-in-what-i-build"), text: "what AI changed in what I build"
    assert_select ".site-footer__cta a[href=?]", root_path(anchor: "contact")
  end

  test "screenshots in 2026 in review are described, load when needed, and come in both sizes" do
    get year_in_review_path
    images = css_select(".review img.review-shot__image")

    assert_equal 8, images.size
    images.each do |image|
      assert image["alt"].present?, image["src"]
      assert_equal [ "1400", "lazy" ], [ image["width"], image["loading"] ]
      paths = [ image["src"], *image["srcset"].split(", ").map { it.split.first } ]
      assert_equal 3, paths.size
      paths.each { assert Rails.public_path.join(it.delete_prefix("/")).exist?, it }
    end
  end

  # The page works out most figures from the data. These sentences are written by hand, so a new
  # count could make them wrong.
  test "what 2026 in review says in words matches the numbers" do
    get year_in_review_path
    page = css_select(".review").text.squish
    projects = YearInReview::MONTHS.map(&:projects)
    this_year = YearInReview::YEARS.last

    assert_includes page, "Both are the most of any year"
    assert_equal this_year, YearInReview::YEARS.max_by(&:days)
    assert_equal this_year, YearInReview::YEARS.max_by(&:contributions)

    assert_includes page, "From January to October I worked on two to nine projects a month. In November it was eighteen, and fourteen in December."
    assert_equal [ 2, 9 ], projects.first(10).minmax
    assert_equal [ 18, 14 ], projects.last(2)

    assert_select ".review [role=img][aria-label*=?]", "darkest days in November and December"
    assert_includes [ 11, 12 ], YearInReview.busiest_day.month
  end

  test "2026 in review has its own share image, and other pages keep the photo" do
    get year_in_review_path
    assert_share_image "2026_in_review_og.png", alt: /contributions on GitHub/

    get about_path
    assert_share_image "porto_daylight_og.jpg", alt: /view across the city/
  end

  private

  def assert_share_image(name, alt:)
    url = "https://simaobelchior.com/images/#{name}"
    assert_select "meta[property='og:image'][content=?]", url
    assert_select "meta[name='twitter:image'][content=?]", url
    assert_match alt, css_select("meta[name='twitter:image:alt']").first["content"]
    assert Rails.public_path.join("images", name).exist?, "#{name} is missing"
  end
end
