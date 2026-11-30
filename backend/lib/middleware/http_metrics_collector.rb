require "prometheus/middleware/collector"

# Rack middleware recording request counts and durations for Prometheus
# (http_server_requests_total, http_server_request_duration_seconds, http_server_exceptions_total).
#
# Labels requests by their Rails route pattern (e.g. "/api/notes/:id(.:format)") instead of
# the raw path, so label cardinality stays bounded; requests that match no route (404s,
# scanners probing random URLs) share the "unmatched" path label.
class HttpMetricsCollector < Prometheus::Middleware::Collector
  UNMATCHED_PATH = "unmatched".freeze

  protected
    def generate_path(env)
      ActionDispatch::Request.new(env).route_uri_pattern || UNMATCHED_PATH
    end
end
