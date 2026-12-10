require "application_system_test_case"

class SecretSantaTest < ApplicationSystemTestCase
  setup do
    User.create!(email: "admin@simaobelchior.com", password: "password123", password_confirmation: "password123")
  end

  test "setting up a Secret Santa, drawing names and opening a link" do
    log_in
    visit admin_secret_santas_path
    click_on "New Secret Santa"
    fill_in "Name", with: "Christmas Eve"
    fill_in "Spending limit", with: "20"
    fill_in "People", with: "Ana\nBruno\nCarla\nDiogo"
    select "Português", from: "Language of their pages"
    click_on "Create Secret Santa"
    assert_text "Christmas Eve is ready."

    select "Ana", from: "One person"
    select "Bruno", from: "The other person"
    click_on "Keep apart"
    assert_text "Ana and Bruno won't draw each other."

    # The language is saved as soon as it's picked
    select "English", from: "Diogo's language"
    assert_text "Diogo's page is now in English."

    click_on "Draw names"
    assert_text "The names are drawn."

    visit find_field("Ana's link").value
    assert_text "Abre a prenda para veres quem te calhou."
    assert_no_selector ".santa-tag__name"

    find("summary").click
    recipient = find(".santa-tag__name").text
    assert_includes %w[Carla Diogo], recipient
    assert_selector ".santa-budget__amount", text: "20 €"
  end

  private

  def log_in
    visit login_path
    fill_in "Email", with: "admin@simaobelchior.com"
    fill_in "Password", with: "password123"
    click_on "Log In"
    assert_text "Logged in successfully"
  end
end
