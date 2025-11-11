class RateLimiterLogin
  MAX_ATTEMPTS = [ 5, 10, 11 ]
  BLOCK_TIMES  = [ 60, 300, 3600 ] # in seconds

  def initialize(app)
    @app = app
  end

  def call(env)
    req = Rack::Request.new(env)
    return @app.call(env) unless req.path == "/auth/login" && req.post?

    ip = req.ip
    blocked_key = "login_blocked:#{ip}"
    fail_key    = "login_failures:#{ip}"

    if $redis.exists?(blocked_key)
      ttl = $redis.ttl(blocked_key)
      return [ 429, { 'Content-Type': "text/plain" }, [ "Login blocked. Try again in #{ttl} seconds.\n" ] ]
    end

    status, headers, response = @app.call(env)

    if status == 401
      failures = $redis.incr(fail_key)

      case failures
      when MAX_ATTEMPTS[0] then $redis.setex(blocked_key, BLOCK_TIMES[0], 1)
      when MAX_ATTEMPTS[1] then $redis.setex(blocked_key, BLOCK_TIMES[1], 1)
      when MAX_ATTEMPTS[2] then $redis.setex(blocked_key, BLOCK_TIMES[2], 1)
      end
    else
      $redis.del(fail_key)
    end

    [ status, headers, response ]
  end
end
