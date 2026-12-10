require "test_helper"

class Admin::SecretSantas::ParticipantsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post login_path, params: { email: "user1@example.com", password: "password" }
  end

  test "needs a login" do
    delete logout_path

    assert_no_difference("SecretSanta::Participant.count") do
      post admin_secret_santa_participants_path(secret_santas(:family)), params: { participant: { name: "Sneaky" } }
    end
    assert_redirected_to login_path

    delete admin_secret_santa_participant_path(secret_santas(:family), secret_santa_participants(:ana))
    assert_redirected_to login_path
    assert SecretSanta::Participant.exists?(secret_santa_participants(:ana).id)
  end

  test "adds someone, in their language" do
    assert_difference("SecretSanta::Participant.count") do
      post admin_secret_santa_participants_path(secret_santas(:family)), params: { participant: { name: "Diogo", locale: "ca" } }
    end
    assert_redirected_to admin_secret_santa_path(secret_santas(:family))
    assert_equal "Diogo was added.", flash[:notice]
    assert_equal "ca", secret_santas(:family).participants.find_by!(name: "Diogo").locale
  end

  test "adding someone after the draw undoes it" do
    post admin_secret_santa_participants_path(secret_santas(:friends)), params: { participant: { name: "Fábio", locale: "pt" } }
    assert_equal "Fábio was added. Draw the names again.", flash[:notice]
    assert_not secret_santas(:friends).reload.drawn?
    assert_nil secret_santa_participants(:dora).reload.recipient
  end

  test "says when a name is taken" do
    assert_no_difference("SecretSanta::Participant.count") do
      post admin_secret_santa_participants_path(secret_santas(:family)), params: { participant: { name: "ana", locale: "en" } }
    end
    assert_equal "Name has already been taken", flash[:alert]
  end

  test "changes someone's language and keeps the draw" do
    patch admin_secret_santa_participant_path(secret_santas(:friends), secret_santa_participants(:dora)), params: { participant: { locale: "ca" } }
    assert_redirected_to admin_secret_santa_path(secret_santas(:friends))
    assert_equal "Dora's page is now in Català.", flash[:notice]
    assert_equal "ca", secret_santa_participants(:dora).reload.locale
    assert secret_santas(:friends).reload.drawn?
  end

  test "removes someone and undoes the draw" do
    assert_difference("SecretSanta::Participant.count", -1) do
      delete admin_secret_santa_participant_path(secret_santas(:friends), secret_santa_participants(:eli))
    end
    assert_equal "Eli was removed. Draw the names again.", flash[:notice]
    assert_not secret_santas(:friends).reload.drawn?
  end

  test "removing someone after the draw only gives whoever drew them someone new" do
    ana, bruno, carla = secret_santa_participants(:ana, :bruno, :carla)
    ana.update!(recipient: bruno)
    bruno.update!(recipient: carla)
    carla.update!(recipient: ana)
    secret_santas(:family).update!(drawn_at: Time.current)

    delete admin_secret_santa_participant_path(secret_santas(:family), bruno)
    assert_equal "Bruno was removed. Ana now has someone else to buy for. Ask Ana to open their link again.", flash[:notice]
    assert secret_santas(:family).reload.drawn?
    assert_equal carla, ana.reload.recipient
    assert_equal ana, carla.reload.recipient
  end

  test "names both people when removing someone after the draw needs a swap" do
    family = secret_santas(:family)
    diogo = family.participants.create!(name: "Diogo")
    eva = family.participants.create!(name: "Eva")
    ana, bruno, carla = secret_santa_participants(:ana, :bruno, :carla)
    family.exclusions.create!(participant: ana, other_participant: carla)
    # Ana can't take over Carla, and Diogo is the only one Ana can swap with
    { ana => bruno, bruno => carla, carla => diogo, diogo => eva, eva => ana }.each do |giver, recipient|
      giver.update!(recipient: recipient)
    end
    family.update!(drawn_at: Time.current)

    delete admin_secret_santa_participant_path(family, bruno)
    assert_equal "Bruno was removed. Ana and Diogo now have someone else to buy for. Ask them to open their links again.", flash[:notice]
    assert_equal [ eva, carla ], [ ana.reload.recipient, diogo.reload.recipient ]
  end

  test "only changes people in the Secret Santa in the address" do
    delete admin_secret_santa_participant_path(secret_santas(:family), secret_santa_participants(:dora))
    assert_response :not_found
    assert SecretSanta::Participant.exists?(secret_santa_participants(:dora).id)
  end
end
