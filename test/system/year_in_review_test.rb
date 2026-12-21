require "application_system_test_case"

class YearInReviewSystemTest < ApplicationSystemTestCase
  test "the branch line reaches each heading with the scroll" do
    visit year_in_review_path
    assert_selector ".review.is-animated"
    assert_no_selector ".review-heading.is-reached", visible: :all

    scroll_to_middle "#review-days"
    assert_selector ".review-heading.is-reached", count: 2, visible: :all

    scroll_to_middle ".site-footer"
    assert_selector ".review-heading.is-reached", count: 9, visible: :all

    scroll_to_middle ".review-hero"
    assert_no_selector ".review-heading.is-reached", visible: :all
  end

  test "charts are held in place while they follow the scroll" do
    visit year_in_review_path
    assert_selector ".review-track.is-pinned", count: 2, visible: :all

    scroll_through ".review-track:has(.review-ai)", 0.02
    assert_selector ".review-ai__share", text: /%\nwith AI in (January|February)/
    top = evaluate_script("document.querySelector('.review-ai').getBoundingClientRect().top")

    scroll_through ".review-track:has(.review-ai)", 1
    assert_selector ".review-ai__share", text: "89%\nwith AI in December"
    assert_in_delta top, evaluate_script("document.querySelector('.review-ai').getBoundingClientRect().top"), 1

    scroll_through ".review-track:has(.review-ai)", 0.02
    assert_selector ".review-ai__share", text: /%\nwith AI in (January|February)/
  end

  test "on a short screen, charts scroll past as they fill in" do
    with_screen(width: 1200, height: 480) do
      visit year_in_review_path
      assert_selector ".review.is-animated"
      assert_no_selector ".is-pinned", visible: :all

      scroll_to_middle "#review-when"
      assert_equal "89% with AI in December", find(".review-ai__share", visible: :all).text(:all, normalize_ws: true)
    end
  end

  test "going back to the page picks up where it was" do
    visit year_in_review_path
    scroll_through ".review-track:has(.review-ai)", 1
    assert_selector ".review-ai__share", text: "89%"
    execute_script("document.querySelector('.site-nav a[href=\"/about\"]').click()")
    assert_selector "h1", text: "The longer story."

    go_back
    assert_selector ".review.is-animated"
    scroll_through ".review-track:has(.review-ai)", 1
    assert_selector ".review-ai__share", text: "89%"
    scroll_through ".review-track:has(.review-ai)", 0.02
    assert_selector ".review-ai__share", text: /with AI in (January|February)/
  end

  test "nothing moves for people who prefer reduced motion" do
    prefer_reduced_motion("reduce")
    visit year_in_review_path

    assert_selector ".review-ai__share", text: "89%\nwith AI in December"
    assert_no_selector ".review.is-animated"
    assert_no_selector ".is-pinned", visible: :all
    assert_equal "none", evaluate_script("getComputedStyle(document.querySelector('.review-hero__digit > span')).animationName")
    # The line is still there, all of it
    assert_operator evaluate_script("document.querySelector('.review-thread').offsetHeight"), :>, 3000
  ensure
    prefer_reduced_motion("")
  end

  private

  def scroll_to_middle(selector)
    execute_script("document.querySelector(arguments[0]).scrollIntoView({ block: 'center', behavior: 'instant' })", selector)
  end

  # Part of the way, from 0 to 1, through a section that's taller than the screen
  def scroll_through(selector, part)
    execute_script(<<~JS, selector, part)
      const box = document.querySelector(arguments[0]).getBoundingClientRect()
      window.scrollTo({ top: scrollY + box.top + (box.height - innerHeight) * arguments[1], behavior: "instant" })
    JS
  end

  def with_screen(width:, height:)
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: width, height: height, deviceScaleFactor: 1, mobile: false)
    yield
  ensure
    browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  def prefer_reduced_motion(value)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: value } ])
  end
end
