class DashboardController < ApplicationController
  before_action :require_member

  def show
    load_dashboard
  end

  def create
    scheduled_session = Session.find(params[:session_id])
    @attendance = @member.session_attendances.build(session: scheduled_session)
    @attendance.save_with_session_lock
    redirect_to dashboard_path, notice: "You joined #{scheduled_session.name}", status: :see_other
  rescue ActiveRecord::RecordInvalid
    load_dashboard
    render :show, status: :unprocessable_content
  end

  private

  def require_member
    @member = Member.find_by(id: session[:member_id])
    return if @member

    reset_session
    redirect_to login_path, alert: "Please log in as a member first"
  end

  def load_dashboard
    @sessions = Session.includes(:room, :trainer).where("starts_at >= ?", Time.current).order(:starts_at)
    @joined_session_ids = @member.session_attendances.pluck(:session_id)
    @attendance_counts = SessionAttendance.where(session_id: @sessions.select(:id)).group(:session_id).count
  end
end
