class TrainerController < ApplicationController
  def show
    @trainer = Trainer.find_by(id: session[:trainer_id])

    unless @trainer
      reset_session
      redirect_to login_path, alert: "Please log in as a trainer first"
      return
    end

    now = Time.current
    @availability_windows = @trainer.availabilityWindows.where("ends_at > ?", now).order(:starts_at)
    @sessions = @trainer.sessions.includes(:room).where("starts_at >= ?", now).order(:starts_at)
  end

  def create
    @availability_window = AvailabilityWindow.new(availability_params)

    unless @availability_window.save_with_trainer_lock!
      render :show, status: :unprocessable_content
    end
  end

  private

  def availability_params
    params.require(:availability_window).permit(:starts_at, :ends_at)
  end
end
