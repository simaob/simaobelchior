require "test_helper"

class SecretSanta::DrawTest < ActiveSupport::TestCase
  PEOPLE = %w[ana bruno carla diogo eva filipe gil helena].freeze

  test "everyone gives one present and gets one, and nobody draws themself" do
    50.times do
      matches = SecretSanta::Draw.new(PEOPLE).matches

      assert_equal PEOPLE.sort, matches.keys.sort
      assert_equal PEOPLE.sort, matches.values.sort
      matches.each { |giver, recipient| assert_not_equal giver, recipient }
    end
  end

  test "keeps pairs apart, either way round" do
    kept_apart = [ %w[ana bruno], %w[carla diogo], %w[eva filipe] ]

    50.times do
      matches = SecretSanta::Draw.new(PEOPLE, kept_apart).matches

      kept_apart.each do |one, other|
        assert_not_equal other, matches[one]
        assert_not_equal one, matches[other]
      end
    end
  end

  test "finds the one draw the rules leave" do
    # Ana can only buy for Diogo, so Diogo has to buy for her, and Bruno and Carla for each other
    kept_apart = [ %w[ana bruno], %w[ana carla] ]

    20.times do
      matches = SecretSanta::Draw.new(%w[ana bruno carla diogo], kept_apart).matches
      assert_equal({ "ana" => "diogo", "diogo" => "ana", "bruno" => "carla", "carla" => "bruno" }, matches)
    end
  end

  test "says when there's no way to draw" do
    assert_nil SecretSanta::Draw.new(%w[ana]).matches
    assert_nil SecretSanta::Draw.new(%w[ana bruno], [ %w[ana bruno] ]).matches
    assert_nil SecretSanta::Draw.new(%w[ana bruno carla], [ %w[ana bruno], %w[carla ana] ]).matches
  end

  test "mends a draw by giving whoever drew the person leaving the one they drew" do
    matches = { "ana" => "bruno", "bruno" => "carla", "carla" => "diogo", "diogo" => "ana" }
    mended = SecretSanta::Draw.new(%w[ana carla diogo]).mend(matches, "bruno")
    assert_equal({ "ana" => "carla", "carla" => "diogo", "diogo" => "ana" }, mended)
  end

  test "mends with a swap when whoever drew them would draw themself" do
    matches = { "ana" => "bruno", "bruno" => "ana", "carla" => "diogo", "diogo" => "carla" }

    20.times do
      mended = SecretSanta::Draw.new(%w[ana carla diogo]).mend(matches, "bruno")

      assert_equal %w[ana carla diogo], mended.keys.sort
      assert_equal %w[ana carla diogo], mended.values.sort
      mended.each { |giver, recipient| assert_not_equal giver, recipient }
      assert_equal 1, (mended.to_a & matches.to_a).size, "Carla or Diogo keeps who they had"
    end
  end

  test "mends with a swap when whoever drew them is kept apart from the one they drew" do
    matches = { "ana" => "bruno", "bruno" => "carla", "carla" => "diogo", "diogo" => "eva", "eva" => "ana" }
    mended = SecretSanta::Draw.new(%w[ana carla diogo eva], [ %w[ana carla] ]).mend(matches, "bruno")

    # Diogo is the only one Ana can swap with
    assert_equal({ "ana" => "eva", "carla" => "diogo", "diogo" => "carla", "eva" => "ana" }, mended)
  end

  test "says when a draw can't be mended" do
    matches = { "ana" => "bruno", "bruno" => "carla", "carla" => "ana" }
    assert_nil SecretSanta::Draw.new(%w[ana carla], [ %w[ana carla] ]).mend(matches, "bruno")
  end

  test "draws differently each time" do
    draws = Array.new(100) { SecretSanta::Draw.new(%w[ana bruno carla diogo]).matches }
    assert_operator draws.uniq.size, :>, 1
  end
end
