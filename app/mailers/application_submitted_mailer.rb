class ApplicationSubmittedMailer < ApplicationMailer
  
  def notify_employer(application)
    @application = application
    mail(
      to: application.job.employer.email,
      subject: "New Application for #{application.job.title}"
    )
  end

  def status_updated(application)
    @application = application
    mail(
      to: application.applicant.email,
      subject: "Your application status has been updated"
    )
  end
  
end
