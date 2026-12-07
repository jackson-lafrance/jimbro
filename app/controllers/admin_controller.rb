class AdminController < ApplicationController
  def show
    @admin = Admin.find_by(id: session[:admin_id])

    unless @admin
      reset_session
      redirect_to login_path, alert: "Please log in as an admin first"
      return
    end

    @rooms = Room.order(:name)
    @sessions = Session.includes(:room, :trainer).where("starts_at >= ?", Time.current).order(:starts_at)
  end

  def create
    @session = Sesssion.new(session_params)

    unless @session.save_with_room_and_trainer_lock!
      render :show, status: :unprocessable_content
    end
  end

  private

  def session_params
    params.require(:sessions).permit(:starts_at, :ends_at, :capacity, :name, :genre)
  end
end
