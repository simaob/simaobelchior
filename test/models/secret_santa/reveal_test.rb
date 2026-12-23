require "test_helper"

class SecretSanta::RevealTest < ActiveSupport::TestCase
  setup do
    @family = secret_santas(:family)
    %w[Diogo Eva].each { |name| @family.participants.create!(name: name) }
    @people = @family.participants.reload.index_by(&:name)
    # Two circles: Ana → Carla → Eva → Ana, and Bruno ↔ Diogo
    { "Ana" => "Carla", "Carla" => "Eva", "Eva" => "Ana", "Bruno" => "Diogo", "Diogo" => "Bruno" }.each do |giver, recipient|
      @people[giver].update!(recipient: @people[recipient])
    end
  end

  test "with clues, whoever gets a present gives the next one" do
    assert_equal [ %w[Carla Eva], %w[Eva Ana], %w[Ana Carla], %w[Bruno Diogo], %w[Diogo Bruno] ], pairs("clues", "Carla")
  end

  test "when guessing, whoever gave the present opens the next one" do
    assert_equal [ %w[Eva Ana], %w[Carla Eva], %w[Ana Carla], %w[Diogo Bruno], %w[Bruno Diogo] ], pairs("guess", "Ana")
  end

  test "marks where another circle starts" do
    turns = SecretSanta::Reveal.new(@family, "clues", first: @people["Diogo"].id).turns
    assert_equal [ false, false, true, false, false ], turns.map(&:new_circle)
  end

  test "starts with the first by name when nobody was picked, or they're not in it" do
    [ nil, "", secret_santa_participants(:dora).id ].each do |first|
      assert_equal "Ana", SecretSanta::Reveal.new(@family, "clues", first: first).turns.first.giver.name
    end
  end

  private

  def pairs(way, first)
    SecretSanta::Reveal.new(@family, way, first: @people[first].id).turns.map { [ it.giver.name, it.recipient.name ] }
  end
end
