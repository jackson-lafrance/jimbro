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
end
