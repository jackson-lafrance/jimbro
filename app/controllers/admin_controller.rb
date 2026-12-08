class AdminController < ApplicationController
  before_action :require_admin

  def show
    @session = Session.new(genre: "group")
    load_dashboard
  end

  def create
    @session = @admin.sessions.build(session_params.merge(genre: "group"))
    @session.save_with_room_and_trainer_lock!
    redirect_to admin_path, status: :see_other
  rescue ActiveRecord::RecordInvalid
    load_dashboard
    render :show, status: :unprocessable_content
  end

  def destroy
    scheduled_session = Session.where(genre: "group").find(params[:id])
    scheduled_session.with_lock do
      scheduled_session.destroy!
    end
    redirect_to admin_path, notice: "Group class cancelled.", status: :see_other
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to admin_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  def require_admin
    @admin = Admin.find_by(id: session[:admin_id])
    return if @admin

    reset_session
    redirect_to login_path, alert: "Please log in as an admin first"
  end

  def load_dashboard
    @rooms = Room.order(:name)
    @trainers = Trainer.order(:name)
    @sessions = Session.includes(:room, :trainer).where("starts_at >= ?", Time.current).order(:starts_at)
  end

  def session_params
    params.require(:session).permit(:starts_at, :ends_at, :capacity, :name, :room_id, :trainer_id)
  end
end
