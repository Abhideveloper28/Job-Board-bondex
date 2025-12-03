class JobExpirationWorker
  include Sidekiq::Worker

  def perform
    Job.where('expires_at <= ?', Time.current).published.find_each do |job|
      job.update(status: 'expired')
    end
  end
end
