require "prometheus/client/formats/text"

# GET /metrics - Prometheus scrape endpoint (text exposition format): HTTP request metrics
# from this process, plus Solid Queue metrics read from the queue database (QueueMetrics).
#
# nginx doesn't proxy /metrics, so only a scraper on the same host can reach it (Puma on
# 127.0.0.1, or the Docker backend on port 8001, published on 127.0.0.1 only). Setting
# METRICS_TOKEN additionally requires "Authorization: Bearer <token>" (Prometheus'
# `authorization` scrape option), for setups where Puma is reachable from elsewhere.
class MetricsController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  before_action :require_token, if: -> { ENV["METRICS_TOKEN"].present? }

  def show
    body = [ Prometheus::Client.registry, QueueMetrics.registry ].compact
      .map { |registry| Prometheus::Client::Formats::Text.marshal(registry) }.join

    render plain: body, content_type: Prometheus::Client::Formats::Text::CONTENT_TYPE
  end

  private
    def require_token
      authenticate_or_request_with_http_token do |token, _options|
        ActiveSupport::SecurityUtils.secure_compare(token, ENV["METRICS_TOKEN"])
      end
    end
end
