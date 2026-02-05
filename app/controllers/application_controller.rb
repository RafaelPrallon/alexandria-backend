class ApplicationController < ActionController::API
  include Authentication
  include ActionController::HttpAuthentication::Token::ControllerMethods
  include Paginable
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :render_forbidden

  private

  def pundit_user
    Current.user
  end

  def render_forbidden
    render json: { error: "Forbidden" }, status: :forbidden
  end
end
