require "rails_helper"
require "prometheus/client/formats/text"

RSpec.describe QueueMetrics do
  # Solid Queue only runs in production, so the test database has no queue tables. Load them
  # inside the example's transaction; SQLite DDL is transactional, so they're rolled back after.
  before do
    ActiveRecord::Migration.suppress_messages { load Rails.root.join("db/queue_schema.rb") }
    allow(described_class).to receive(:enabled?).and_return(true)
  end

  let(:output) { Prometheus::Client::Formats::Text.marshal(described_class.registry) }

  def enqueue(queue: "default", scheduled_at: Time.current)
    SolidQueue::Job.create!(queue_name: queue, class_name: "ExampleJob", arguments: {}, scheduled_at: scheduled_at)
  end

  def register_process(kind, heartbeat: Time.current)
    SolidQueue::Process.create!(kind: kind, name: "#{kind.downcase}-#{SecureRandom.hex(4)}", pid: rand(1000..9999),
      hostname: "test", last_heartbeat_at: heartbeat)
  end

  it "counts jobs by state and queue" do
    2.times { enqueue }
    enqueue(queue: "mailers")
    enqueue(scheduled_at: 1.hour.from_now)

    enqueue.tap do |job|
      job.ready_execution.destroy!
      SolidQueue::ClaimedExecution.create!(job: job, process: register_process("Worker"))
    end
    enqueue(queue: "mailers").tap do |job|
      job.ready_execution.destroy!
      SolidQueue::FailedExecution.create!(job: job, exception: RuntimeError.new("boom"))
    end

    expect(output).to include(
      'solid_queue_jobs{state="ready",queue="default"} 2.0',
      'solid_queue_jobs{state="ready",queue="mailers"} 1.0',
      'solid_queue_jobs{state="scheduled",queue="default"} 1.0',
      'solid_queue_jobs{state="claimed",queue="default"} 1.0',
      'solid_queue_jobs{state="failed",queue="mailers"} 1.0'
    )
  end

  it "reports how long the oldest ready job has waited" do
    travel_to(Time.zone.parse("2026-11-30 10:00:00")) { enqueue }

    travel_to(Time.zone.parse("2026-11-30 10:02:30")) do
      expect(output).to include("solid_queue_oldest_ready_job_age_seconds 150.0")
    end
  end

  it "reports zero wait and no job series when the queue is empty" do
    expect(output).to include("solid_queue_oldest_ready_job_age_seconds 0.0")
    expect(output).not_to match(/^solid_queue_jobs\{/)
  end

  it "counts only processes with a recent heartbeat" do
    register_process("Worker")
    register_process("Dispatcher")
    register_process("Worker", heartbeat: 10.minutes.ago)

    expect(output).to include(
      'solid_queue_processes{kind="worker"} 1.0',
      'solid_queue_processes{kind="dispatcher"} 1.0'
    )
  end

  it "is skipped when Solid Queue isn't the job backend" do
    allow(described_class).to receive(:enabled?).and_call_original

    expect(described_class.registry).to be_nil
  end

  it "returns nil and logs when the queue database fails" do
    allow(SolidQueue::ReadyExecution).to receive(:group).and_raise(ActiveRecord::StatementInvalid, "no such table")
    allow(Rails.logger).to receive(:error)

    expect(described_class.registry).to be_nil
    expect(Rails.logger).to have_received(:error).with(/Queue metrics unavailable/)
  end
end
