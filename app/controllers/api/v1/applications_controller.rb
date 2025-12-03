module Api
  module V1
    class ApplicationsController < Api::V1::BaseController
      include Rails.application.routes.url_helpers
      before_action :authenticate_user!
      before_action :set_job, only: [:index, :create]
      before_action :set_application, only: [:show, :update]

      def index
        unless current_user == @job.employer
          return render json: { error: "Not authorized" }, status: :forbidden
        end

        applications = @job.applications
        render json: applications
      end

      def new
        @job = Job.find_by!(slug: params[:job_id])
        @application = Application.new
        respond_to do |format|
          format.html # renders new.html.erb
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
        # Only job owner can update application
        unless current_user == @application.job.employer
          return render json: { error: "Not authorized" }, status: :forbidden
        end

        if @application.update(application_params)
          render json: @application
        else
          render json: { errors: @application.errors.full_messages }, status: :unprocessable_entity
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
