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
