FactoryBot.define do
  factory :job do
    title       { "Rails Developer" }
    description { "Job description" }
    location    { "Remote" }
    category    { "Software" }
    salary_min  { 50_000 }
    salary_max  { 100_000 }
    expires_at  { 30.days.from_now }

    employer { association :employer }
    slug { "rails-developer" }

    status { :published } # If you have enum draft/published
  end
end
