require "test_helper"

class Admin::GamesControllerTest < ActionDispatch::IntegrationTest
  def log_in
    post login_path, params: { email: "user1@example.com", password: "password" }
  end

  test "should redirect to login when not authenticated" do
    get admin_games_path
    assert_redirected_to login_path
  end

  test "shows each level's numbers" do
    GameEvent.record(game: "building-blobs", level: "2-4", name: "started", data: {}, ip: "203.0.113.1", user_agent: "Chrome")
    GameEvent.record(game: "building-blobs", level: "2-4", name: "finished", data: { "moves" => 10, "par" => 10, "stars" => 3, "hints" => 0 }, ip: "203.0.113.1", user_agent: "Chrome")
    log_in

    get admin_games_path
    assert_response :success
    assert_select "h1", "Games"
    assert_select "#game-building-blobs h2", "Building Blobs"
    assert_select "#game-building-blobs tbody tr", 1
    assert_select "#game-building-blobs tbody td", text: "10 / 10"
    assert_select "nav.admin-bar a[aria-current=page]", "Games"
  end

  test "shows which choices people make, and only the columns a game has" do
    GameEvent.record(game: "palminho", level: "judo", name: "started", data: { "kid" => "tiago" }, ip: "203.0.113.1", user_agent: "Chrome")
    GameEvent.record(game: "palminho", level: "judo", name: "finished", data: { "kid" => "tiago", "stars" => 3 }, ip: "203.0.113.1", user_agent: "Chrome")
    log_in

    get admin_games_path
    assert_response :success
    assert_select "#game-palminho .game-choice", /Kid:\s+tiago 100%/
    assert_select "#game-palminho th", text: "Moves / par", count: 0
    assert_select "#game-palminho th", text: "Hints per finish", count: 0
    assert_select "#game-palminho th", text: "★★★"
  end

  test "shows how long an idle game's chapters take, and who came back" do
    GameEvent.record(game: "smitch", level: "1-startup", name: "returned", data: { "session" => 3, "away_hours" => 9, "days" => 1.5 }, ip: "203.0.113.1", user_agent: "Chrome")
    GameEvent.record(game: "smitch", level: "1-startup", name: "finished", data: { "minutes" => 95, "played_minutes" => 38, "sessions" => 3, "days" => 1.5 }, ip: "203.0.113.1", user_agent: "Chrome")
    log_in

    get admin_games_path
    assert_response :success
    assert_select "#game-smitch .game-returns", /Came back:\s+1 player\s+100%\s+· 1 return\s+· typically 9 h away\s+· session 3\s+· 1.5 days after starting/
    assert_select "#game-smitch td", text: /1 h 35 min\s+\(38 min played\)/
    assert_select "#game-smitch th", text: "★★★", count: 0
  end

  test "keeps the period on the way to the Visits page" do
    log_in

    get admin_games_path(period: "today")
    assert_select "nav.admin-bar a[href=?]", admin_visits_path(period: "today"), "Visits"
    assert_select "nav.admin-bar a[href=?]", admin_games_path(period: "today"), "Games"

    get admin_games_path(period: "30d")
    assert_select "nav.admin-bar a[href=?]", admin_visits_path, "Visits"
  end

  test "says when there's nothing yet" do
    log_in

    get admin_games_path(period: "7d")
    assert_response :success
    assert_select ".card-body", /No level events in this period/
  end
end
