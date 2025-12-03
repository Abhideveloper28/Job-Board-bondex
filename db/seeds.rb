# create employers
puts "Creating users..."

5.times do
  u = User.create!(email: Faker::Internet.unique.email, password: 'password', role: :employer, name: Faker::Name.name)
  u.create_employer_profile!(company_name: Faker::Company.name, website: Faker::Internet.url, location: Faker::Address.city)
  3.times do
    u.jobs.create!(title: Faker::Job.title, description: Faker::Lorem.paragraph(sentence_count: 4), location: Faker::Address.city, category: Faker::Job.field, salary_min: 40000, salary_max: 90000, status: :published)
  end
end

# job seekers
5.times do
  s = User.create!(email: Faker::Internet.unique.email, password: 'password', role: :job_seeker, name: Faker::Name.name)
  s.create_job_seeker_profile!(bio: Faker::Lorem.paragraph)
end


puts "Creating applications..."

job_seekers = User.job_seeker.to_a
jobs = Job.all.to_a

jobs.each do |job|
  # Each job gets between 1 and 5 applications
  rand(1..5).times do
    applicant = job_seekers.sample

    Application.create!(
      job: job,
      applicant: applicant,
      cover_letter: Faker::Lorem.paragraph(sentence_count: 3),
      status: Application.statuses.keys.sample
    )
  end
end

puts "Seed data created successfully!"