# Screenshots of 2026 in review, for docs/year-in-review.md and pull requests. Saved to
# tmp/year-in-review-screenshots/ at 2x:
#
#   bin/rails test script/year_in_review_screenshots_test.rb -n test_screenshots
#
# The copies in docs/screenshots/year-in-review are 1x (committed, so keep them small):
#
#   SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/year-in-review bin/rails test script/year_in_review_screenshots_test.rb -n test_screenshots
#
# The picture shown when the page is shared has the year's totals on it, so it needs making again
# when they change. This one saves over public/images/2026_in_review_og.png:
#
#   bin/rails test script/year_in_review_screenshots_test.rb -n test_share_image
#
# Not part of the test suite (it lives outside test/ and drives a browser). It uses the test
# database and headless Chrome, with the clock on a day without a seasonal look.
require "application_system_test_case"

class YearInReviewScreenshotsTest < ApplicationSystemTestCase
  OUT = Rails.root.join(ENV.fetch("SCREENSHOT_DIR", "tmp/year-in-review-screenshots"))
  SCALE = Integer(ENV.fetch("SCREENSHOT_SCALE", "2"))
  SHARE_IMAGE = Rails.public_path.join("images/2026_in_review_og.png")
  DESKTOP = { width: 1280, height: 820 }.freeze
  PHONE = { width: 390, height: 844 }.freeze

  setup { travel_to Time.zone.local(2027, 1, 15, 10) }
  teardown { page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride") }

  test "screenshots" do
    FileUtils.mkdir_p(OUT)

    open_page(**DESKTOP)
    shot "01-top"
    shot "02-years", at: ".review-years"
    shot "03-days", at: "#review-days"
    shot "05-projects", through: "#review-projects", part: 1
    shot "06-ai", through: "#review-ai", part: 0.5
    shot "09-side-projects", at: "#review-side"
    shot "10-kronflow-and-website", at: ".review-band"
    shot "11-at-work", at: "#review-work"
    shot "12-closing", at: "#review-closing"

    open_page(**PHONE)
    shot "07-top-phone"
    shot "08-projects-phone", through: "#review-projects", part: 1
  end

  # The top of the page, laid out again to fit
  test "share image" do
    open_page(width: 1200, height: 630, scale: 1)
    execute_script(<<~JS)
      document.head.insertAdjacentHTML("beforeend", `<style>
        .site-header, .review > :not(.review-hero), .site-footer, .review-axis, .review-hero__lede { display: none !important }
        html { scrollbar-width: none }
        .review-hero { position: relative; box-sizing: border-box; height: 630px; padding: 48px 0 0 }
        .review-hero .site-wrap { max-width: none; padding-inline: 64px }
        .review-hero__title { flex-wrap: nowrap; font-size: 206px }
        .review-hero__rest { font-size: 74px; white-space: nowrap }
        .review-hero__stats { grid-template-columns: repeat(4, auto); justify-content: space-between; gap: 32px; margin-top: 36px !important }
        .review-hero__stats dt { font-size: 22px }
        .review-hero__stats dd { font-size: 62px }
        .review-skyline { position: absolute; right: 64px; bottom: 0; left: 64px; gap: 5px; height: 168px; margin: 0 }
      </style>`)
    JS
    finish_animations
    page.save_screenshot(SHARE_IMAGE.to_s)
  end

  private

  def open_page(width:, height:, scale: SCALE)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: width, height: height, deviceScaleFactor: scale, mobile: width == PHONE[:width])
    visit year_in_review_path
    assert_selector ".review.is-animated"
    assert page.evaluate_async_script(<<~JS)
      // Goes down the page first, so everything that plays once has played
      const done = arguments[0]
      const down = async () => {
        for (let top = 0; top < document.body.scrollHeight; top += innerHeight / 2) {
          window.scrollTo({ top, behavior: "instant" })
          await new Promise(resolve => setTimeout(resolve, 40))
        }
      }
      document.fonts.ready.then(down).then(() => done(true))
    JS
  end

  # At a heading, or part of the way through the scroll of a chart that's held in place
  def shot(name, at: nil, through: nil, part: nil)
    execute_script(<<~JS, at, through, part)
      const [at, through, part] = arguments
      const box = document.querySelector(at || through || "body").closest(through ? ".review-track" : "*").getBoundingClientRect()
      window.scrollTo({ top: at ? scrollY + box.top - 60 : through ? scrollY + box.top + (box.height - innerHeight) * part : 0, behavior: "instant" })
    JS
    finish_animations
    page.save_screenshot(OUT.join("#{name}.png").to_s)
  end

  # Some only begin once others have, so it takes a few goes
  def finish_animations
    5.times do
      sleep 0.15
      # One that never ends, like the scroll hint's arrow, stops where it began
      execute_script(<<~JS)
        document.getAnimations().forEach((animation) => animation.effect.getComputedTiming().endTime === Infinity ? animation.cancel() : animation.finish())
      JS
    end
  end
end
