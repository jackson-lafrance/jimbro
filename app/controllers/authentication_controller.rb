class AuthenticationController < ApplicationController
  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    member = Member.where("LOWER(email) = ?", email).first
    trainer = Trainer.where("LOWER(email) = ?", email).first
    admin = Admin.where("LOWER(email) = ?", email).first

    if member
      if member&.authenticate(params[:password].to_s)
        reset_session
        session[:member_id] = member.id
        redirect_to dashboard_path
      else
        flash.now[:alert] = "Invalid email or password"
        render :new, status: :unprocessable_content
      end
    elsif trainer
      if trainer&.authenticate(params[:password].to_s)
        reset_session
        session[:trainer_id] = trainer.id
        redirect_to trainer_path
      else
        flash.now[:alert] = "Invalid email or password"
        render :new, status: :unprocessable_content
      end
    elsif admin
      if admin&.authenticate(params[:password].to_s)
        reset_session
        session[:admin_id] = admin.id
        redirect_to admin_path
      else
        flash.now[:alert] = "Invalid email or password"
        render :new, status: :unprocessable_content
      end
    else
      flash.now[:alert] = "Invalid email or password"
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to login_path, status: :see_other
  end
end
