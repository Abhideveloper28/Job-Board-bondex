FactoryBot.define do
  factory :application do
    job
    applicant { association :job_seeker }
    cover_letter { "Hello, I'm applying" }
    status { :pending }
  end
end
