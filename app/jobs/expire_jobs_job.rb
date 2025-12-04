class ExpireJobsJob < ApplicationJob
  queue_as :default

  def perform
    Job.where("expires_at < ?", Time.current)
       .where(status: :published)
       .find_each do |job|
      job.update!(status: :expired)
      Rails.logger.info "Expired Job ##{job.id} - #{job.title}"
    end
  end
end
