class DashboardController  < ApplicationController
  def show
    @member = Member.find_by(id: session[:member_id])

    unless @member
      reset_session
      redirect_to login_path, alert: "Please log in first"
    end
  end
end
