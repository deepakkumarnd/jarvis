require "prometheus/client"
require Rails.root.join("lib/middleware/http_metrics_collector").to_s

# Prometheus metrics, exported at GET /metrics (see MetricsController).
#
# Metrics live in the default in-process store, which suits Puma's default single process.
# If you run several Puma workers (WEB_CONCURRENCY > 1), switch to
# Prometheus::Client::DataStores::DirectFileStore so every worker's samples are aggregated.
#
# Outermost middleware, so every request is timed, including ones rejected early
# (host authorization, SSL redirect).
Rails.application.config.middleware.insert_before 0, HttpMetricsCollector
