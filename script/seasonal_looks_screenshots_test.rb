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
# database and headless Chrome, and moves the clock to a day in each season. The snow and
# confetti are caught mid-fall, so they land somewhere different each time.
require "application_system_test_case"

class SeasonalLooksScreenshotsTest < ApplicationSystemTestCase
  OUT = Rails.root.join(ENV.fetch("SCREENSHOT_DIR", "tmp/seasonal-looks-screenshots"))
  SCALE = Integer(ENV.fetch("SCREENSHOT_SCALE", "2"))
  PHONE = 390
  DESKTOP = 1280

  test "screenshots" do
    FileUtils.mkdir_p(OUT)

    travel_to Time.zone.local(2026, 12, 20, 10)
    visit root_path
    assert_selector "body.season-christmas"
    shot "01-christmas-home", width: DESKTOP, height: 820
    shot "02-christmas-home-phone", width: PHONE, height: 1130
    visit blog_path
    shot "03-christmas-blog", width: DESKTOP, height: 560

    travel_to Time.zone.local(2026, 12, 31, 10)
    visit root_path
    assert_selector "body.season-new-year"
    shot "04-new-year-home", width: DESKTOP, height: 820
    visit about_path
    shot "05-new-year-about", width: DESKTOP, height: 560
  end

  private

  # Shows the page at that size, waits for the photo, and saves it
  def shot(name, width:, height:)
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: width, height: height, deviceScaleFactor: SCALE, mobile: width == PHONE)
    assert page.evaluate_async_script(<<~JS)
      const done = arguments[0]
      Promise.all([...document.images].map(image => image.decode().catch(() => {}))).then(() => done(true))
    JS
    sleep 0.5
    page.save_screenshot(OUT.join("#{name}.png").to_s)
  ensure
    # Back to the normal window, so later clicks land where Selenium expects
    browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
