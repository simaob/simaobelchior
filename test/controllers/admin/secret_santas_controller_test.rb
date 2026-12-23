require "test_helper"

class Admin::SecretSantasControllerTest < ActionDispatch::IntegrationTest
  setup do
    post login_path, params: { email: "user1@example.com", password: "password" }
  end

  test "needs a login" do
    delete logout_path

    get admin_secret_santas_path
    assert_redirected_to login_path

    get admin_secret_santa_path(secret_santas(:friends))
    assert_redirected_to login_path

    assert_no_difference("SecretSanta.count") do
      post admin_secret_santas_path, params: { secret_santa: { name: "Sneaky", budget: 5 } }
    end
    assert_redirected_to login_path

    post draw_admin_secret_santa_path(secret_santas(:family))
    assert_redirected_to login_path
    assert_not secret_santas(:family).reload.drawn?
  end

  test "lists the Secret Santas" do
    get admin_secret_santas_path
    assert_response :success
    assert_select "td a[href=?]", admin_secret_santa_path(secret_santas(:family)), text: "Family Christmas"
    assert_select ".admin-bar a[aria-current=page]", text: "Secret Santa"
  end

  test "makes a Secret Santa with its people" do
    get new_admin_secret_santa_path
    assert_response :success

    assert_difference("SecretSanta.count") do
      post admin_secret_santas_path, params: { secret_santa: { name: "Cousins", budget: 20, people: "Rita\nZé", people_locale: "pt" } }
    end
    secret_santa = SecretSanta.find_by!(name: "Cousins")
    assert_redirected_to admin_secret_santa_path(secret_santa)
    assert_equal [ [ "Rita", "pt" ], [ "Zé", "pt" ] ], secret_santa.participants.map { [ it.name, it.locale ] }
  end

  test "shows what's wrong with a bad Secret Santa, keeping the people typed in" do
    assert_no_difference("SecretSanta.count") do
      post admin_secret_santas_path, params: { secret_santa: { name: "", budget: 0, people: "Rita\nZé" } }
    end
    assert_response :unprocessable_entity
    assert_select ".alert-danger li", text: "Name can't be blank"
    assert_select "textarea[name='secret_santa[people]']", text: "Rita\nZé"
  end

  test "shows each person's link and the rules, but not who got whom until asked" do
    get admin_secret_santa_path(secret_santas(:friends))
    assert_response :success

    participant = secret_santa_participants(:dora)
    assert_select "input[readonly][value=?]", secret_santa_url(participant.token)
    assert_select "#reveal input[readonly][value=?]", secret_santa_reveal_url(secret_santas(:friends).reveal_token)
    assert_select "details summary", text: "Who got whom (spoilers)"
    assert_select "details li", text: "Dora → Eli"
    assert_select "[data-turbo-confirm=?]", "Remove Dora? Whoever drew them gets someone else, sometimes along with one other person. Everyone else keeps who they have."
  end

  test "updates the name and the budget" do
    get edit_admin_secret_santa_path(secret_santas(:family))
    assert_response :success
    assert_select "textarea[name='secret_santa[people]']", count: 0

    patch admin_secret_santa_path(secret_santas(:family)), params: { secret_santa: { name: "Christmas Eve", budget: 30 } }
    assert_redirected_to admin_secret_santa_path(secret_santas(:family))
    assert_equal [ "Christmas Eve", 30 ], secret_santas(:family).reload.values_at(:name, :budget)
  end

  test "deletes a Secret Santa" do
    assert_difference("SecretSanta.count", -1) do
      delete admin_secret_santa_path(secret_santas(:family))
    end
    assert_redirected_to admin_secret_santas_path
  end

  test "draws the names" do
    post draw_admin_secret_santa_path(secret_santas(:family))
    assert_redirected_to admin_secret_santa_path(secret_santas(:family))
    assert secret_santas(:family).reload.drawn?
    assert_equal "The names are drawn. Each person's link now shows who they got.", flash[:notice]
  end

  test "says why it can't draw the names" do
    secret_santas(:family).exclusions.create!(participant: secret_santa_participants(:ana), other_participant: secret_santa_participants(:bruno))

    post draw_admin_secret_santa_path(secret_santas(:family))
    assert_redirected_to admin_secret_santa_path(secret_santas(:family))
    assert_equal "There's no way to draw names with these rules. Remove a rule or add someone.", flash[:alert]
    assert_not secret_santas(:family).reload.drawn?
  end
end
