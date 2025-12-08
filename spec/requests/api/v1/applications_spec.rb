require "rails_helper"

RSpec.describe "API::V1::Applications", type: :request do
  let!(:employer)   { create(:employer) }
  let!(:job_seeker) { create(:job_seeker) }
  let!(:job)        { create(:job, employer: employer, slug: "test-job") }

   describe "GET /index" do
    it "allows employer to see applications" do
      application = create(:application, job: job)

      get "/api/v1/jobs/#{job.slug}/applications",
          headers: auth_headers(employer).merge("ACCEPT" => "application/json")

      expect(response).to have_http_status(:ok)
    end

    it "forbids job seeker" do
      get "/api/v1/jobs/#{job.slug}/applications",
          headers: auth_headers(job_seeker).merge("ACCEPT" => "application/json")

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /create" do
    it "allows job seeker to apply" do
      payload = { cover_letter: "My cover letter" }

      post "/api/v1/jobs/#{job.slug}/applications",
           params: payload.to_json,
           headers: auth_headers(job_seeker).merge("CONTENT_TYPE" => "application/json")

      expect(response).to have_http_status(:created)
    end

    it "rejects employer applying" do
      post "/api/v1/jobs/#{job.slug}/applications",
           params: { cover_letter: "Test" }.to_json,
           headers: auth_headers(employer).merge("CONTENT_TYPE" => "application/json")

      expect(response).to have_http_status(:forbidden)
    end

    it "uploads resume" do
      file = fixture_file_upload("test.pdf", "application/pdf")

      post "/api/v1/jobs/#{job.slug}/applications",
           params: { cover_letter: "Test", resume: file },
           headers: auth_headers(job_seeker),
           as: :multipart

      expect(response).to have_http_status(:created)
    end
  end

  describe "GET /show" do
    it "shows the application" do
      application = create(:application, job: job)

      get "/api/v1/applications/#{application.id}",
          headers: auth_headers(job_seeker)

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /update" do
    it "allows employer to update status" do
      application = create(:application, job: job)

      patch "/api/v1/applications/#{application.id}",
            params: { application: { status: "reviewing" } }.to_json,
            headers: auth_headers(employer).merge("CONTENT_TYPE" => "application/json")

      expect(response).to have_http_status(:ok)
    end

    it "denies job seeker" do
      application = create(:application, job: job)

      patch "/api/v1/applications/#{application.id}",
            params: { application: { status: "reviewing" } }.to_json,
            headers: auth_headers(job_seeker).merge("CONTENT_TYPE" => "application/json")

      expect(response).to have_http_status(:forbidden)
    end
  end
end
