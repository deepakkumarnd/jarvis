require "prometheus/client"

# Prometheus metrics for Solid Queue, read from its database at scrape time (see MetricsController).
#
# Jobs run in Solid Queue's own processes, so in-memory metrics recorded there never reach
# Puma's /metrics. The queue database is shared by all of them, so querying it gives accurate
# numbers however many processes run. Each scrape builds a fresh registry, so queues and
# process kinds that no longer exist drop out instead of reporting stale values.
#
# Only active where Solid Queue is the Active Job backend (production).
class QueueMetrics
  # Execution tables that store the queue name themselves
  QUEUED_STATES = {
    "ready" => SolidQueue::ReadyExecution,
    "scheduled" => SolidQueue::ScheduledExecution,
    "blocked" => SolidQueue::BlockedExecution
  }.freeze
  # These get the queue name from their job
  JOB_STATES = {
    "claimed" => SolidQueue::ClaimedExecution,
    "failed" => SolidQueue::FailedExecution
  }.freeze

  def self.enabled? = Rails.application.config.active_job.queue_adapter == :solid_queue

  # A registry with the current queue metrics, or nil when disabled or the queue database fails
  def self.registry
    return unless enabled?

    new.registry
  rescue ActiveRecord::ActiveRecordError => e
    Rails.logger.error("Queue metrics unavailable: #{e.class}: #{e.message}")
    nil
  end

  def registry
    Prometheus::Client::Registry.new.tap do |registry|
      record_jobs(registry)
      record_oldest_ready_job(registry)
      record_processes(registry)
    end
  end

  private
    def record_jobs(registry)
      gauge = registry.gauge(:solid_queue_jobs,
        docstring: "Solid Queue jobs by state (ready, scheduled, claimed, failed, blocked) and queue",
        labels: %i[ state queue ])

      counts = QUEUED_STATES.to_h { |state, model| [ state, model.group(:queue_name).count ] }
      JOB_STATES.each do |state, model|
        counts[state] = model.joins(:job).group("solid_queue_jobs.queue_name").count
      end

      counts.each do |state, by_queue|
        by_queue.each { |queue, count| gauge.set(count, labels: { state: state, queue: queue }) }
      end
    end

    def record_oldest_ready_job(registry)
      oldest = SolidQueue::ReadyExecution.minimum(:created_at)
      registry.gauge(:solid_queue_oldest_ready_job_age_seconds,
        docstring: "How long the oldest job ready to run has been waiting for a worker (0 when none)")
        .set(oldest ? (Time.current - oldest).clamp(0, nil) : 0)
    end

    def record_processes(registry)
      gauge = registry.gauge(:solid_queue_processes,
        docstring: "Solid Queue processes with a recent heartbeat, by kind",
        labels: %i[ kind ])
      SolidQueue::Process.where(last_heartbeat_at: SolidQueue.process_alive_threshold.ago..)
        .group(:kind).count
        .each { |kind, count| gauge.set(count, labels: { kind: kind.downcase }) }
    end
end
