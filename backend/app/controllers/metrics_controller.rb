require "prometheus/client/formats/text"

# GET /metrics - Prometheus scrape endpoint (text exposition format): HTTP request metrics
# from this process, plus Solid Queue metrics read from the queue database (QueueMetrics).
#
# With the systemd setup nginx doesn't proxy /metrics, so only a scraper on the same host can
# reach Puma on 127.0.0.1. With Docker it's at https://api.jarvis.local:800/metrics (through nginx),
# which may be open to the network. Setting METRICS_TOKEN requires "Authorization: Bearer <token>"
# (Prometheus' `authorization` scrape option); bin/compose insists on it when the port is on the network.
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
