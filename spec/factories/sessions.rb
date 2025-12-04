FactoryBot.define do
  factory :session do
    token { SecureRandom.hex(20) }
    association :user
  end
end
