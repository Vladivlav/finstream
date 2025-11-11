class RateLimiter
  REQUESTS_PER_SEC_LIMIT = 5

  def initialize(app)
    @app = app
  end

  def call(env)
    req = Rack::Request.new(env)

    return @app.call(env) if req.path == "/login" && req.post?

    ip  = req.ip
    key = "rate_limiter:#{ip}"
    now = Time.now.to_f

    $redis.zadd(key, now, SecureRandom.uuid)
    $redis.zremrangebyscore(key, 0, now - 1)

    requests_count = $redis.zcount(key, now - 1, now)

    if requests_count > REQUESTS_PER_SEC_LIMIT
      return [ 429, { 'Content-Type': "text/plain" }, [ "Rate limit exceeded.\n" ] ]
    end

    @app.call(env)
  end
end
