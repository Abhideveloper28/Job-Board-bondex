FactoryBot.define do
  factory :user do
    name { "Test User" }
    email { Faker::Internet.email }
    password { "password" }

    trait :job_seeker do
      role { :job_seeker }
    end

    trait :employer do
      role { :employer }
    end
  end

  factory :employer, parent: :user do
    role { :employer }
  end

  factory :job_seeker, parent: :user do
    role { :job_seeker }
  end
end
