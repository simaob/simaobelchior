# Screenshots of the site's Christmas and new year looks (see Season), for docs/seasonal-looks.md
# and pull requests. Saved to tmp/seasonal-looks-screenshots/ at 2x:
#
#   bin/rails test script/seasonal_looks_screenshots_test.rb
#
# The copies in docs/screenshots/seasonal-looks are 1x (committed, so keep them small):
#
#   SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/seasonal-looks bin/rails test script/seasonal_looks_screenshots_test.rb
#
# Not part of the test suite (it lives outside test/ and drives a browser). It uses the test
# database and headless Chrome, and moves the clock to a day in each season. The animations are
# paused at the same moment in every screenshot, so retaking them only changes what has changed.
require "application_system_test_case"

class SeasonalLooksScreenshotsTest < ApplicationSystemTestCase
  OUT = Rails.root.join(ENV.fetch("SCREENSHOT_DIR", "tmp/seasonal-looks-screenshots"))
  SCALE = Integer(ENV.fetch("SCREENSHOT_SCALE", "2"))
  PHONE = 390
  DESKTOP = 1280

  test "screenshots" do
    FileUtils.mkdir_p(OUT)
    article = Article.create!(title: "An example post", published_at: Time.zone.local(2026, 11, 20),
      body: "<p>This post is only here for the screenshots, to show an article page.</p>" * 3)

    travel_to Time.zone.local(2026, 12, 20, 10)
    visit root_path
    assert_selector "body.season-christmas .site-brand .season-mark--tree"
    shot "01-christmas-home", width: DESKTOP, height: 820
    shot "02-christmas-home-phone", width: PHONE, height: 1130
    visit article_path(article.slug)
    shot "03-christmas-article", width: DESKTOP, height: 640

    travel_to Time.zone.local(2026, 12, 31, 10)
    visit root_path
    assert_selector "body.season-new-year .site-brand .season-mark--fireworks"
    shot "04-new-year-home", width: DESKTOP, height: 820
    visit blog_path
    shot "05-new-year-blog", width: DESKTOP, height: 640
  end

  private

  # Shows the page at that size, waits for the photo, pauses the animations and saves it
  def shot(name, width:, height:)
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: width, height: height, deviceScaleFactor: SCALE, mobile: width == PHONE)
    assert page.evaluate_async_script(<<~JS)
      const done = arguments[0]
      Promise.all([...document.images].map(image => image.decode().catch(() => {}))).then(() => done(true))
    JS
    page.execute_script(<<~JS)
      // The star mid-twinkle and both fireworks mid-burst; the snow and confetti where they start
      document.getAnimations().forEach(animation => {
        animation.pause()
        const target = animation.effect.target
        animation.currentTime = target.matches(".season-mark__burst + .season-mark__burst") ? 200 :
          target.matches(".season-mark__burst") ? 1100 : 600
      })
    JS
    sleep 0.3
    page.save_screenshot(OUT.join("#{name}.png").to_s)
  ensure
    # Back to the normal window, so later clicks land where Selenium expects
    browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
