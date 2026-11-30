require "rails_helper"

RSpec.describe "Prometheus metrics", type: :request, signed_out: true do
  it "exports request metrics labelled by route pattern" do
    get "/api/notes/123"
    get "/no/such/route"
    get "/metrics"

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to start_with("text/plain; version=0.0.4")
    expect(response.body).to include("# TYPE http_server_requests_total counter")
    expect(response.body).to match(%r{http_server_requests_total\{code="401",method="get",path="/api/notes/:id\(\.:format\)"\} \d})
    expect(response.body).to match(/http_server_requests_total\{code="404",method="get",path="unmatched"\} \d/)
    expect(response.body).to include("http_server_request_duration_seconds_bucket")
    expect(response.body).not_to include("/api/notes/123")
  end

  it "includes Solid Queue metrics when available" do
    queue_registry = Prometheus::Client::Registry.new
    queue_registry.gauge(:solid_queue_oldest_ready_job_age_seconds, docstring: "test").set(42)
    allow(QueueMetrics).to receive(:registry).and_return(queue_registry)

    get "/metrics"

    expect(response.body).to include("http_server_requests_total", "solid_queue_oldest_ready_job_age_seconds 42.0")
  end

  it "still serves request metrics when queue metrics are unavailable" do
    allow(QueueMetrics).to receive(:registry).and_return(nil)

    get "/metrics"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("http_server_requests_total")
    expect(response.body).not_to include("solid_queue_")
  end

  context "when METRICS_TOKEN is set" do
    before { stub_const("ENV", ENV.to_h.merge("METRICS_TOKEN" => "s3cret")) }

    it "rejects requests without the token" do
      get "/metrics"

      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects a wrong token" do
      get "/metrics", headers: { "Authorization" => "Bearer nope" }

      expect(response).to have_http_status(:unauthorized)
    end

    it "accepts the right token" do
      get "/metrics", headers: { "Authorization" => "Bearer s3cret" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("http_server_requests_total")
    end
  end
end
