require "test_helper"

class Admin::SecretSantas::ExclusionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post login_path, params: { email: "user1@example.com", password: "password" }
  end

  test "needs a login" do
    delete logout_path

    assert_no_difference("SecretSanta::Exclusion.count") do
      post admin_secret_santa_exclusions_path(secret_santas(:family)), params: { exclusion: keep_apart(:ana, :bruno) }
    end
    assert_redirected_to login_path
  end

  test "keeps two people apart" do
    assert_difference("SecretSanta::Exclusion.count") do
      post admin_secret_santa_exclusions_path(secret_santas(:family)), params: { exclusion: keep_apart(:bruno, :ana) }
    end
    assert_redirected_to admin_secret_santa_path(secret_santas(:family))
    assert_equal "Ana and Bruno won't draw each other.", flash[:notice]
  end

  test "keeping people apart after the draw undoes it" do
    post admin_secret_santa_exclusions_path(secret_santas(:friends)), params: { exclusion: keep_apart(:dora, :eli) }
    assert_equal "Dora and Eli won't draw each other. Draw the names again.", flash[:notice]
    assert_not secret_santas(:friends).reload.drawn?
  end

  test "says what's wrong with a pair" do
    post admin_secret_santa_exclusions_path(secret_santas(:family)), params: { exclusion: keep_apart(:ana, :ana) }
    assert_equal "Pick two different people", flash[:alert]

    secret_santas(:family).exclusions.create!(participant: secret_santa_participants(:ana), other_participant: secret_santa_participants(:carla))
    assert_no_difference("SecretSanta::Exclusion.count") do
      post admin_secret_santa_exclusions_path(secret_santas(:family)), params: { exclusion: keep_apart(:carla, :ana) }
    end
    assert_equal "Ana and Carla are already kept apart", flash[:alert]
  end

  test "lets a pair draw each other again" do
    exclusion = secret_santas(:family).exclusions.create!(participant: secret_santa_participants(:ana), other_participant: secret_santa_participants(:bruno))

    assert_difference("SecretSanta::Exclusion.count", -1) do
      delete admin_secret_santa_exclusion_path(secret_santas(:family), exclusion)
    end
    assert_equal "Ana and Bruno can draw each other again.", flash[:notice]
  end

  test "only pairs people in the Secret Santa in the address" do
    assert_no_difference("SecretSanta::Exclusion.count") do
      post admin_secret_santa_exclusions_path(secret_santas(:family)), params: { exclusion: keep_apart(:ana, :dora) }
    end
    assert_response :not_found
  end

  private

  def keep_apart(one, other)
    { participant_id: secret_santa_participants(one).id, other_participant_id: secret_santa_participants(other).id }
  end
end
