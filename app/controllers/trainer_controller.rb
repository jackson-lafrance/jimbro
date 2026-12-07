class TrainerController < ApplicationController
  before_action :require_trainer

  def show
    @availability_window = AvailabilityWindow.new
    load_dashboard
  end

  def create
    @availability_window = @trainer.availabilityWindows.build(availability_params)
    @availability_window.save_with_trainer_lock!
    redirect_to trainer_path, status: :see_other
  rescue ActiveRecord::RecordInvalid
    load_dashboard
    render :show, status: :unprocessable_content
  end

  private

  def require_trainer
    @trainer = Trainer.find_by(id: session[:trainer_id])
    return if @trainer

    reset_session
    redirect_to login_path, alert: "Please log in as a trainer first"
  end

  def load_dashboard
    now = Time.current
    @availability_windows = @trainer.availabilityWindows.where("ends_at > ?", now).order(:starts_at)
    @sessions = @trainer.sessions.includes(:room).where("starts_at >= ?", now).order(:starts_at)
  end

  def availability_params
    params.require(:availability_window).permit(:starts_at, :ends_at)
  end
end
