class Api::V1::UsersController < Api::V1::ApiController

  def get_score
    render json: { success: true, score: current_user.score }.to_json, status: 200
  end

  def update
    if current_user.update(update_params)
      render json: { success: true }, status: 200

    else
      render json: { success: false, message: current_user.errors.full_messages.first }, status: 200
    end
  end

  def add_score
    current_user.score += params[:add_score].to_i
    current_user.save
    render json: { success: true, score: current_user.score }.to_json, status: 200
  end

  def delete_user
    current_user.destroy
    render json: { success: true }, status: 200
  end

  private
    def update_params
      user_params = params.permit(:password, :password_confirmation, :email)

      if params[:name].present?
        full_name = params[:name]&.split(' ')
        first_name = full_name && full_name.first
        last_name = full_name && full_name[1..-1].join(' ')

        user_params = user_params.merge({first_name: first_name || "", last_name: last_name || ""})
      end

      user_params
    end
end
