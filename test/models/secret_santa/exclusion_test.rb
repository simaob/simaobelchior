require "test_helper"

class SecretSanta::ExclusionTest < ActiveSupport::TestCase
  setup do
    @family = secret_santas(:family)
    @ana, @bruno = secret_santa_participants(:ana, :bruno)
  end

  test "keeps a pair apart once, whichever way round they're picked" do
    exclusion = @family.exclusions.create!(participant: @bruno, other_participant: @ana)
    assert_operator exclusion.participant_id, :<, exclusion.other_participant_id
    assert_equal "Ana and Bruno", exclusion.names

    [ [ @ana, @bruno ], [ @bruno, @ana ] ].each do |one, other|
      again = SecretSanta::Exclusion.new(secret_santa: @family, participant: one, other_participant: other)
      assert_not again.valid?
      assert_equal [ "Ana and Bruno are already kept apart" ], again.errors.full_messages
    end
  end

  test "needs two different people" do
    exclusion = SecretSanta::Exclusion.new(secret_santa: @family, participant: @ana, other_participant: @ana)
    assert_not exclusion.valid?
    assert_equal [ "Pick two different people" ], exclusion.errors.full_messages
  end

  test "goes when either person is removed" do
    @family.exclusions.create!(participant: @ana, other_participant: @bruno)

    assert_difference -> { SecretSanta::Exclusion.count }, -1 do
      @bruno.destroy
    end
  end
end
