module Api
  module V1
    class JobsController < Api::V1::BaseController
      before_action :set_job, only: [:show, :edit, :update, :destroy]
      before_action :require_employer!, only: [:create]

      def index
        jobs = Job.active

        if user_signed_in?
          if current_user.employer?
            @jobs = current_user.jobs.active
          else
            @jobs = Job.published
          end
        else
          @jobs = Job.published
        end

        respond_to do |format|
            format.html
            format.json  { render json: @jobs }
        end
      end

      def show
        respond_to do |format|
          format.html
          format.json { render json: @job.as_json(include: { employer: { only: [:id, :name] } }) }
        end
      end

      def new
        return redirect_to jobs_path, alert: "Only employers can add jobs" unless current_user&.employer?

        @job = Job.new
      end

      def create
        @job = current_user.jobs.build(job_params)

        if @job.save
          respond_to do |format|
            format.html { redirect_to job_path(@job), notice: "Job created successfully!" }
            format.json { render json: @job, status: :created }
          end
        else
          respond_to do |format|
            format.html { render :new, status: :unprocessable_entity }
            format.json { render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity }
          end
        end
      end

      def edit
        authorize @job
      end

      def update
        if @job.update(job_params)
          respond_to do |format|
            format.html { redirect_to job_path(@job), notice: "Job updated successfully!" }
            format.json { render json: @job }
          end
        else
          respond_to do |format|
            format.html { render :edit, status: :unprocessable_entity }
            format.json { render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity }
          end
        end
      end


      def destroy
        authorize @job
        @job.soft_delete!
        head :no_content
      end

      private

      def set_job
        @job = Job.find_by(slug: params[:id]) || Job.find(params[:id])
      end

      def job_params
        params.require(:job).permit(:title, :description, :location, :category, :salary_min, :salary_max, :expires_at)
      end
    end
  end
end
