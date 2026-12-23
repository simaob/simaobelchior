# Screenshots of Secret Santa with invented people, for docs/secret-santa.md and pull requests.
# Saved to tmp/secret-santa-screenshots/ at 2x:
#
#   bin/rails test script/secret_santa_screenshots_test.rb
#
# The copies in docs/screenshots/secret-santa are 1x (committed, so keep them small):
#
#   SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/secret-santa bin/rails test script/secret_santa_screenshots_test.rb
#
# Not part of the test suite (it lives outside test/ and drives a browser). It uses the test
# database, so nothing is kept, and headless Chrome. Each page is shot at a phone's or a
# desktop's width, at a height that fits it.
require "application_system_test_case"

class SecretSantaScreenshotsTest < ApplicationSystemTestCase
  OUT = Rails.root.join(ENV.fetch("SCREENSHOT_DIR", "tmp/secret-santa-screenshots"))
  SCALE = Integer(ENV.fetch("SCREENSHOT_SCALE", "2"))
  PHONE = 390
  DESKTOP = 1280

  test "screenshots" do
    FileUtils.mkdir_p(OUT)
    log_in

    visit new_admin_secret_santa_path
    fill_in "Name", with: "Family Christmas #{Date.current.year}"
    fill_in "Spending limit", with: "25"
    fill_in "People", with: "Ana\nBruno\nCarla\nDiogo\nEva\nFilipe"
    select "Português", from: "Language of their pages"
    shot "01-admin-new", width: DESKTOP, height: 980
    click_on "Create Secret Santa"
    assert_text "is ready"

    people = SecretSanta.last.participants.index_by(&:name)
    keep_apart "Ana", "Bruno"
    keep_apart "Carla", "Diogo"
    select "English", from: "Diogo's language"
    assert_text "Diogo's page is now in English."
    select "Català", from: "Eva's language"
    assert_text "Eva's page is now in Català."

    visit secret_santa_path(people["Eva"].token)
    assert_selector ".santa-waiting"
    shot "06-page-ca-not-drawn", width: PHONE, height: 610

    visit admin_secret_santa_path(SecretSanta.last)
    click_on "Draw names"
    assert_text "The names are drawn."
    shot "02-admin-drawn", width: DESKTOP, height: 1180

    visit secret_santa_path(people["Ana"].token)
    shot "03-page-pt-closed", width: PHONE, height: 760
    open_present
    shot "04-page-pt-open", width: PHONE, height: 880

    visit secret_santa_path(people["Diogo"].token)
    open_present
    shot "05-page-en-open", width: PHONE, height: 880

    visit secret_santa_path(people["Eva"].token)
    open_present
    shot "07-page-ca-desktop", width: DESKTOP, height: 940

    token = SecretSanta.last.reveal_token
    visit secret_santa_reveal_path(token)
    shot "08-reveal-pt-ways", width: PHONE, height: 1040
    click_on "Pistas"
    shot "09-reveal-pt-who-first", width: PHONE, height: 900
    click_on "Ana"
    shot "10-reveal-pt-clues", width: PHONE, height: 960

    visit secret_santa_reveal_way_path(token, "guess", lang: "en")
    click_on "Diogo"
    open_present
    shot "11-reveal-en-guess-open", width: PHONE, height: 1160

    visit secret_santa_reveal_way_path(token, "countdown", lang: "ca")
    find("summary").click
    shot "12-reveal-ca-countdown", width: PHONE, height: 800
    click_on "Mostra qui ha tocat a qui", wait: 8
    shot "13-reveal-ca-done", width: PHONE, height: 640
  end

  private

  def log_in
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123")
    visit login_path
    fill_in "Email", with: "admin@example.com"
    fill_in "Password", with: "password123"
    click_on "Log In"
    assert_text "Logged in successfully"
  end

  def keep_apart(one, other)
    select one, from: "One person"
    select other, from: "The other person"
    click_on "Keep apart"
    assert_text "#{one} and #{other} won't draw each other."
  end

  def open_present
    find("summary").click
    assert_selector ".santa-tag__name"
  end

  # Shows the page at that size, waits for the lid and the tag to finish moving, and saves it
  def shot(name, width:, height:)
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: width, height: height, deviceScaleFactor: SCALE, mobile: width == PHONE)
    sleep 0.8
    page.save_screenshot(OUT.join("#{name}.png").to_s)
  ensure
    # Back to the normal window, so later clicks land where Selenium expects
    browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
