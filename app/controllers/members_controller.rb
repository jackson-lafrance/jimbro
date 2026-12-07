class MembersController < ApplicationController
  def new
    @member = Member.new
  end

  def create
    @member = Member.new(member_params)

    if @member.save
      redirect_to login_path
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def member_params
    params.require(:member).permit(
      :name, :email, :dob, :gender, :phone, :height, :weight, :password, :password_confirmation
    )
  end
end
