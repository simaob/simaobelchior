require "test_helper"

class SecretSantaRevealsControllerTest < ActionDispatch::IntegrationTest
  OLD_IPHONE = { "User-Agent" => "Mozilla/5.0 (iPhone; CPU iPhone OS 16_7_10 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1" }

  setup { @token = secret_santas(:friends).reveal_token }

  test "offers three ways, without giving names away" do
    get secret_santa_reveal_path(@token)
    assert_response :success
    assert_select ".santa-way", count: 3
    assert_no_match(/Dora|Eli/, response.body)
  end

  test "starts in the language most people have, and keeps the one picked" do
    secret_santas(:friends).participants.update_all(locale: "ca")
    get secret_santa_reveal_path(@token)
    assert_select "html[lang=ca]"

    get secret_santa_reveal_path(@token, lang: "pt")
    assert_select "html[lang=pt-PT]"
    assert_select "a.santa-way[href=?]", secret_santa_reveal_way_path(@token, "clues", lang: "pt")

    get secret_santa_reveal_path(@token, lang: "xx")
    assert_select "html[lang=ca]"
  end

  test "asks who goes first, except when it's all at once" do
    get secret_santa_reveal_way_path(@token, "guess")
    assert_select ".santa-name", count: 2

    get secret_santa_reveal_way_path(@token, "countdown")
    assert_response :success
    assert_select ".santa-name", count: 0
    assert_select ".santa-countdown__numbers span", count: 5
  end

  test "with clues, hides who the present is for" do
    get secret_santa_reveal_turn_path(@token, "clues", 1, first: secret_santa_participants(:dora).id, lang: "en")
    assert_select "h1", "Dora, it's your turn!"
    assert_select "details:not([open]) .santa-tag__name", "Eli"
    assert_select "details:not([open]) a", "Next: Eli"
  end

  test "when guessing, hides who the present is from" do
    get secret_santa_reveal_turn_path(@token, "guess", 2, first: secret_santa_participants(:dora).id, lang: "en")
    assert_select "h1", "Eli, it's your turn!"
    assert_select "details:not([open]) .santa-tag__label", "Eli's present is from"
    assert_select "details:not([open]) .santa-tag__name", "Dora"
    assert_select "details a", "See who had whom"
  end

  test "goes to the end after the last turn" do
    [ 0, 3 ].each do |step|
      get secret_santa_reveal_turn_path(@token, "clues", step)
      assert_redirected_to secret_santa_reveal_done_path(@token)
    end

    get secret_santa_reveal_done_path(@token)
    assert_select ".santa-pairs li", count: 2
  end

  test "waits for the names to be drawn" do
    token = secret_santas(:family).reveal_token
    get secret_santa_reveal_path(token, lang: "en")
    assert_select ".santa-waiting", /haven't been drawn yet/
    assert_select ".santa-way", count: 0

    [ secret_santa_reveal_way_path(token, "clues", lang: "en"), secret_santa_reveal_turn_path(token, "clues", 1, lang: "en"),
      secret_santa_reveal_done_path(token, lang: "en") ].each do |path|
      get path
      assert_redirected_to secret_santa_reveal_path(token, lang: "en")
    end
  end

  test "doesn't open with a person's token, or a made-up one" do
    [ secret_santa_participants(:dora).token, "MadeUpToken0000000000000" ].each do |token|
      get secret_santa_reveal_done_path(token)
      assert_response :not_found
    end
  end

  test "keeps the address to itself, and works on older phones" do
    assert_no_difference -> { PageView.count } do
      get secret_santa_reveal_path(@token), headers: OLD_IPHONE
    end
    assert_response :success
    assert_equal "no-referrer", response.headers["Referrer-Policy"]
    assert_select "meta[name=robots][content=?]", "noindex, nofollow"
  end
end
