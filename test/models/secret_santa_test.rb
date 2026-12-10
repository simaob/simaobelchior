require "test_helper"

class SecretSantaTest < ActiveSupport::TestCase
  test "needs a name and a budget over zero" do
    secret_santa = SecretSanta.new(budget: 0)
    assert_not secret_santa.valid?
    assert_includes secret_santa.errors[:name], "can't be blank"
    assert_includes secret_santa.errors[:budget], "must be greater than 0"
  end

  test "adds the people listed, once each, with the language picked" do
    secret_santa = SecretSanta.create!(name: "Cousins", budget: 20, people: "Rita\n\n  zé  \nrita\nMaria", people_locale: "ca")

    assert_equal [ "Maria", "Rita", "zé" ], secret_santa.participants.reload.map(&:name)
    assert_equal [ "ca" ], secret_santa.participants.map(&:locale).uniq
    assert_equal 3, secret_santa.participants.map(&:token).compact.uniq.size
  end

  test "draws names" do
    secret_santa = secret_santas(:family)
    assert secret_santa.draw

    assert secret_santa.drawn?
    participants = secret_santa.participants.reload
    assert_equal participants.sort_by(&:id), participants.map(&:recipient).sort_by(&:id)
    participants.each { |participant| assert_not_equal participant, participant.recipient }
  end

  test "keeps everyone's link when drawing again" do
    secret_santa = secret_santas(:friends)
    tokens = secret_santa.participants.map(&:token)

    assert secret_santa.draw
    assert_equal tokens, secret_santa.participants.reload.map(&:token)
  end

  test "says why it can't draw names" do
    secret_santa = secret_santas(:family)
    # Ana and Bruno could then only buy for Carla
    secret_santa.exclusions.create!(participant: secret_santa_participants(:ana), other_participant: secret_santa_participants(:bruno))

    assert_not secret_santa.draw
    assert_equal [ "There's no way to draw names with these rules. Remove a rule or add someone." ], secret_santa.errors.full_messages
    assert_not secret_santa.drawn?
    assert_equal [ nil ], secret_santa.participants.reload.map(&:recipient_id).uniq
  end

  test "needs two people to draw names" do
    secret_santa = SecretSanta.create!(name: "Just me", budget: 10, people: "Simão")

    assert_not secret_santa.draw
    assert_equal [ "Add at least two people before drawing names." ], secret_santa.errors.full_messages
  end

  test "clears the draw" do
    secret_santa = secret_santas(:friends)

    assert secret_santa.clear_draw
    assert_not secret_santa.reload.drawn?
    assert_equal [ nil ], secret_santa.participants.reload.map(&:recipient_id).uniq
    assert_not secret_santa.clear_draw, "there was no draw left to clear"
  end

  test "deletes its people and rules with it" do
    secret_santa = secret_santas(:family)
    secret_santa.exclusions.create!(participant: secret_santa_participants(:ana), other_participant: secret_santa_participants(:bruno))

    assert_difference -> { SecretSanta::Participant.count } => -3, -> { SecretSanta::Exclusion.count } => -1 do
      secret_santa.destroy
    end
  end
end
