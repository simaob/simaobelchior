# Limits login attempts, and refuses addresses only scanners ask for, such as
# /.env or anything ending in .php, with the robot_bouncer gem. Three of those in
# ten minutes refuse everything from that address for an hour. Each refusal is a
# line in the log.
#
# Counted in memory, not in Solid Cache: the footer says IP addresses aren't
# stored, and Solid Cache would keep them in the database. A deploy starts the
# counts again. Tests keep their own store, which counts nothing.
Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new unless Rails.env.test?

RobotBouncer::Rules.limit_sign_ins path: "/login", per_address: 10
RobotBouncer::Rules.block_scanners
RobotBouncer::Rules.log_refusals
