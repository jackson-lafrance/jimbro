class DashboardController < ApplicationController
  before_action :require_member

  def show
    load_dashboard
  end

  def create
    scheduled_session = Session.where(genre: "group").find(params[:session_id])
    @attendance = @member.session_attendances.build(session: scheduled_session)
    @attendance.save_with_session_lock
    redirect_to dashboard_path, notice: "You joined #{scheduled_session.name}", status: :see_other
  rescue ActiveRecord::RecordInvalid
    load_dashboard
    render :show, status: :unprocessable_content
  end

  def destroy
    attendance = @member.session_attendances.find_by!(session_id: params[:session_id])
    personal_training = attendance.session.genre == "personal"
    attendance.cancel!
    message = personal_training ? "Personal training cancelled. You can book another time below." : "You left the group class."
    redirect_to dashboard_path, notice: message, status: :see_other
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to dashboard_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  def book
    window = AvailabilityWindow.find(params[:availability_window_id])
    slot = available_pt_slots(window).find do |candidate|
      candidate[:starts_at].iso8601 == params[:starts_at]
    end
    room = slot && slot[:rooms].find { |candidate| candidate.id.to_s == params[:room_id].to_s }

    unless room
      @booking_errors = [ "That time or room is no longer available. Please choose another slot." ]
      load_dashboard
      render :show, status: :unprocessable_content
      return
    end

    scheduled_session = Session.new(
      name: "Personal training with #{window.trainer.name}",
      genre: "personal", capacity: 1, trainer: window.trainer, room: room,
      starts_at: slot[:starts_at], ends_at: slot[:ends_at]
    )

    Session.transaction do
      scheduled_session.save_with_room_and_trainer_lock!
      @attendance = @member.session_attendances.build(session: scheduled_session)
      @attendance.save_with_session_lock
    end

    redirect_to dashboard_path, notice: "You booked #{scheduled_session.name}", status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    @booking_errors = error.record.errors.full_messages
    load_dashboard
    render :show, status: :unprocessable_content
  rescue ActiveRecord::RecordNotFound
    redirect_to dashboard_path, alert: "That availability no longer exists. Please choose another slot.", status: :see_other
  end

  private

  def require_member
    @member = Member.find_by(id: session[:member_id])
    return if @member

    reset_session
    redirect_to login_path, alert: "Please log in as a member first"
  end

  def load_dashboard
    now = Time.current
    @dashboard_summary = MemberDashboardSummary.find(@member.id)
    @availability_windows = AvailabilityWindow.includes(:trainer).where("ends_at > ?", now).order(:starts_at)
    @selected_window = @availability_windows.find_by(id: params[:availability_window_id])
    @slots = @selected_window ? available_pt_slots(@selected_window) : []

    @joined_session_ids = @member.session_attendances.pluck(:session_id)
    @sessions = Session.where(genre: "group").or(Session.where(id: @joined_session_ids))
      .includes(:room, :trainer).where("starts_at >= ?", now).order(:starts_at)
    @attendance_counts = SessionAttendance.where(session_id: @sessions.select(:id)).group(:session_id).count
  end

  def available_pt_slots(window)
    slots = []
    cursor = window.starts_at
    now = Time.current

    while cursor + 60.minutes <= window.ends_at
      starts_at = cursor
      ends_at = starts_at + 60.minutes
      cursor += 60.minutes

      next if starts_at <= now

      overlapping = Session.where(
        "starts_at < ? AND ends_at > ?",
        ends_at, starts_at
      )

      next if overlapping.where(trainer_id: window.trainer_id).exists?
      next if @member.sessions.merge(overlapping).exists?

      rooms = Room
        .where.not(id: overlapping.select(:room_id))
        .order(:name)
        .to_a

      next if rooms.empty?

      slots << {
        starts_at: starts_at,
        ends_at: ends_at,
        rooms: rooms
      }
    end
    slots
  end
end
