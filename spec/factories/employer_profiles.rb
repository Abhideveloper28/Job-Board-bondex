FactoryBot.define do
  factory :employer_profile do
    user { nil }
    company_name { "MyString" }
    website { "MyString" }
    location { "MyString" }
    description { "MyText" }
  end
end
