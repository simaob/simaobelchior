require "test_helper"

class SecretSantasControllerTest < ActionDispatch::IntegrationTest
  BROWSER = { "User-Agent" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Safari/537.36" }
  OLD_IPHONE = { "User-Agent" => "Mozilla/5.0 (iPhone; CPU iPhone OS 16_7_10 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1" }

  test "shows who they got and how much to spend, in Portuguese" do
    get secret_santa_path(secret_santa_participants(:dora).token)
    assert_response :success

    assert_select "html[lang=pt-PT]"
    assert_select "h1", "Ho ho ho, Dora!"
    assert_select ".santa-eyebrow", "Amigo Secreto · Friends"
    assert_select "details:not([open]) .santa-tag__name", "Eli"
    assert_select ".santa-budget__amount", "15 €"
  end

  test "shows the page in English" do
    get secret_santa_path(secret_santa_participants(:eli).token)

    assert_select "html[lang=en]"
    assert_select ".santa-tag__label", "You're buying a present for"
    assert_select ".santa-tag__name", "Dora"
    assert_select ".santa-budget__amount", "€15"
  end

  test "says when the names haven't been drawn yet, in Catalan" do
    get secret_santa_path(secret_santa_participants(:carla).token)
    assert_response :success

    assert_select "html[lang=ca]"
    assert_select ".santa-waiting", /Encara no s'ha fet el sorteig/
    assert_select ".santa-tag", count: 0
    assert_select ".santa-budget__amount", "25 €"
  end

  test "keeps the page out of search engines" do
    get secret_santa_path(secret_santa_participants(:dora).token)
    assert_select "meta[name=robots][content=?]", "noindex, nofollow"
  end

  test "keeps the address with the token from other sites" do
    get secret_santa_path(secret_santa_participants(:dora).token)
    assert_equal "no-referrer", response.headers["Referrer-Policy"]
  end

  test "doesn't know a made-up token" do
    get secret_santa_path("MadeUpToken0000000000000")
    assert_response :not_found
  end

  test "isn't counted as a visit, since the address holds the token" do
    assert_no_difference -> { PageView.count } do
      get secret_santa_path(secret_santa_participants(:dora).token), headers: BROWSER
    end
  end

  test "works on phones too old for the rest of the site" do
    get about_path, headers: OLD_IPHONE
    assert_response :not_acceptable

    get secret_santa_path(secret_santa_participants(:dora).token), headers: OLD_IPHONE
    assert_response :success
  end

  test "has the same text in every language" do
    english = keys_in(I18n.t("secret_santa", locale: :en))
    SecretSanta::Participant::LANGUAGES.each_key do |locale|
      assert_equal english, keys_in(I18n.t("secret_santa", locale: locale)), "#{locale} is missing text or has extra"
    end
  end

  private

  # Every key, however deep, and one for each item in a list
  def keys_in(text, path = "")
    case text
    when Hash then text.flat_map { |key, value| keys_in(value, "#{path}.#{key}") }.sort
    when Array then text.each_index.map { |index| "#{path}.#{index}" }
    else [ path ]
    end
  end
end
