require "test_helper"

# See config/initializers/rack_attack.rb. The rules are on in every test, but
# counting needs a cache that keeps something, which the tests' doesn't.
class RackAttackTest < ActionDispatch::IntegrationTest
  setup do
    @store = Rack::Attack.cache.store
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
    freeze_time
  end

  teardown { Rack::Attack.cache.store = @store }

  test "the eleventh login attempt in ten minutes is refused, even with the right password" do
    10.times do
      log_in password: "wrong"
      assert_response :unprocessable_entity
    end

    log_in
    assert_response :too_many_requests
    assert_nil session[:user_id]

    log_in path: "/login/"
    assert_response :too_many_requests
    log_in path: "/login.json"
    assert_response :too_many_requests
  end

  test "the login limit leaves other addresses and pages alone, and ends after ten minutes" do
    11.times { log_in password: "wrong" }
    assert_response :too_many_requests

    get login_path
    assert_response :success
    log_in from: "203.0.113.6"
    assert_redirected_to admin_root_path

    travel 10.minutes
    log_in
    assert_redirected_to admin_root_path
  end

  test "an address only scanners ask for is refused, and logged" do
    log = capture_log { get "/.env" }

    assert_response :forbidden
    assert_match "Rack::Attack blocklist fail2ban scanners ip=127.0.0.1 GET /.env", log
  end

  test "a page asked for as PHP is refused too" do
    get "/about.php"
    assert_response :forbidden
  end

  test "three of them refuse everything from that address for an hour, and nothing from others" do
    2.times { get "/wp-login.php" }
    get blog_path
    assert_response :success

    get "/.git/config"
    get blog_path
    assert_response :forbidden
    get blog_path, env: { "REMOTE_ADDR" => "203.0.113.6" }
    assert_response :success

    travel 1.hour
    get blog_path
    assert_response :success
  end

  private
    def log_in(password: "password", path: login_path, from: "127.0.0.1")
      post path, params: { email: "user1@example.com", password: password }, env: { "REMOTE_ADDR" => from }
    end

    def capture_log
      output = StringIO.new
      logger = ActiveSupport::Logger.new(output)
      Rails.logger.broadcast_to(logger)
      yield
      output.string
    ensure
      Rails.logger.stop_broadcasting_to(logger)
    end
end
