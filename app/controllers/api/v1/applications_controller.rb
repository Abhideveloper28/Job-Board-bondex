module Api
  module V1
    class ApplicationsController < Api::V1::BaseController
      include Rails.application.routes.url_helpers
      before_action :authenticate_api_user
      before_action :set_job, only: [:index, :create], if: -> { params[:job_id].present? }
      before_action :set_application, only: [:show, :update]

     def index
      if current_user.employer?
        unless @job
          return render json: { error: "Job not specified" }, status: :unprocessable_entity
        end

        @applications = @job.applications
      else
        return render json: { error: "Not authorized" }, status: :forbidden
      end

      respond_to do |format|
        format.json { render json: @applications }
        format.html
      end
    end


      def new
        @job = Job.find_by!(slug: params[:job_id])
        @application = Application.new
        respond_to do |format|
          format.html
        end
      end

      def create
        unless current_user.job_seeker?
          return respond_to do |format|
            format.html { redirect_to job_path(@job.slug), alert: "Only job seekers can apply." }
            format.json { render json: { error: "Only job seekers can apply" }, status: :forbidden }
          end
        end

        @application = @job.applications.new(
          applicant: current_user,
          cover_letter: params[:cover_letter]
        )

        @application.resume.attach(params[:resume]) if params[:resume].present?

        if @application.save
          ApplicationSubmittedMailer.notify_employer(@application).deliver_later
          respond_to do |format|
            format.html { redirect_to job_path(@job.slug), notice: "Application submitted successfully!" }
            format.json { render json: application_json(@application), status: :created }
          end
        else
          respond_to do |format|
            format.html { render :new, status: :unprocessable_entity }
            format.json { render json: { errors: @application.errors.full_messages }, status: :unprocessable_entity }
          end
        end
      end

      def show
        render json: @application
      end

     def update
        unless current_user == @application.job.employer
          respond_to do |format|
            format.html do
              redirect_back fallback_location: api_v1_applications_path,
                            alert: "Not authorized"
            end

            format.json do
              render json: { error: "Not authorized" }, status: :forbidden
            end
          end
          return
        end

        if @application.update(application_params)
          ApplicationSubmittedMailer.status_updated(@application).deliver_now
          respond_to do |format|
            format.html do
              redirect_back fallback_location: api_v1_applications_path(job_id: @application.job_id),
                            notice: "Application updated successfully!"
            end

            format.json do
              render json: @application, status: :ok
            end
          end
        else
          respond_to do |format|
            format.html do
              redirect_back fallback_location: api_v1_applications_path(job_id: @application.job_id),
                            alert: @application.errors.full_messages.to_sentence
            end

            format.json do
              render json: { errors: @application.errors.full_messages },
                     status: :unprocessable_entity
            end
          end
        end
      end

      private

      def application_json(application)
        {
          id: application.id,
          job_id: application.job_id,
          applicant_id: application.applicant_id,
          cover_letter: application.cover_letter,
          status: application.status,
          resume_url: application.resume.attached? ? url_for(application.resume) : nil,
          created_at: application.created_at,
          updated_at: application.updated_at
        }
      end

      def set_job
        @job = Job.find_by(slug: params[:job_id]) || Job.find(params[:id])
      end

      def set_application
        @application = Application.find(params[:id])
      end

      def application_params
        params.require(:application).permit(:status)
      end
    end
  end
end
