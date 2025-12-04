FactoryBot.define do
  factory :job_seeker_profile do
    user { nil }
    resume { false }
    bio { "MyText" }
  end
end
