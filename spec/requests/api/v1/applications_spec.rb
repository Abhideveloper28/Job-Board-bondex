require "rails_helper"

RSpec.describe "API::V1::Applications", type: :request do
  let(:headers) { { "ACCEPT" => "application/json" } }

  let!(:employer) { create(:employer) }
  let!(:job_seeker) { create(:job_seeker) }
  let!(:job) { create(:job, employer: employer, slug: "test-job") }

  #
  # GET /index
  #
  describe "GET /index" do
    it "allows employer to see applications" do
      application = create(:application, job: job)

      sign_in(employer)

      get "/api/v1/jobs/#{job.slug}/applications", headers: headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.first["id"]).to eq(application.id)
    end

    it "forbids job seeker" do
      sign_in(job_seeker)

      get "/api/v1/jobs/#{job.slug}/applications", headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to eq("Not authorized")
    end
  end

  #
  # POST /create
  #
  describe "POST /create" do
    it "allows job seeker to apply" do
      sign_in(job_seeker)

      payload = { cover_letter: "My cover letter" }

      post "/api/v1/jobs/#{job.slug}/applications",
        params: payload,
        headers: headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["cover_letter"]).to eq("My cover letter")
      expect(body["applicant_id"]).to eq(job_seeker.id)
    end

    it "rejects employer applying" do
      sign_in(employer)

      post "/api/v1/jobs/#{job.slug}/applications",
        params: { cover_letter: "Test" },
        headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to eq("Only job seekers can apply")
    end

    it "uploads resume" do
      sign_in(job_seeker)

      file = fixture_file_upload("test.pdf", "application/pdf")

      post "/api/v1/jobs/#{job.slug}/applications",
        params: { cover_letter: "Test", resume: file },
        headers: headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["resume_url"]).to be_present
    end
  end

  #
  # GET /show
  #
  describe "GET /show" do
    it "shows the application" do
      application = create(:application, job: job)

      sign_in(job_seeker) # anyone with rights can view

      get "/api/v1/applications/#{application.id}", headers: headers

      expect(response).to have_http_status(:ok)
    end
  end

  #
  # PATCH /update
  #
  describe "PATCH /update" do
    it "allows employer to update status" do
      application = create(:application, job: job)

      sign_in(employer)

      patch "/api/v1/applications/#{application.id}",
        params: { application: { status: "reviewing" } },
        headers: headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("reviewing")
    end

    it "denies job seeker" do
      application = create(:application, job: job)

      sign_in(job_seeker)

      patch "/api/v1/applications/#{application.id}",
        params: { application: { status: "reviewing" } },
        headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to eq("Not authorized")
    end
  end
end
