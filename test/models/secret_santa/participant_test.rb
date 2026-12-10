require "test_helper"

class SecretSanta::ParticipantTest < ActiveSupport::TestCase
  test "gets a token for their link" do
    participant = secret_santas(:family).participants.create!(name: "Diogo")
    assert_equal 24, participant.token.length
  end

  test "needs a name that isn't taken in the same Secret Santa, whatever the case" do
    assert_not secret_santas(:family).participants.new(name: " ana ").valid?
    assert secret_santas(:friends).participants.new(name: "Ana").valid?
  end

  test "can't share a name with someone in the same Secret Santa, even skipping the validation" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      secret_santas(:family).participants.new(name: "ANA").save!(validate: false)
    end
  end

  test "has a page in English, Portuguese or Catalan" do
    participant = secret_santa_participants(:ana)
    assert_equal "Português", participant.language

    participant.locale = "es"
    assert_not participant.valid?
  end

  test "leaves the person who drew them without anyone when removed" do
    secret_santa_participants(:eli).destroy
    assert_nil secret_santa_participants(:dora).reload.recipient
  end
end
