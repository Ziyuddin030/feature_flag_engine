class ApplicationController < ActionController::API
  rescue_from FeatureNotFoundError, with: :render_not_found
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable
  rescue_from ActionController::ParameterMissing, with: :render_bad_request

  private

  def render_not_found(error)
    render json: { error: error.message }, status: :not_found
  end

  def render_unprocessable(error)
    render json: { error: error.record.errors.full_messages },
           status: :unprocessable_entity
  end

  def render_bad_request(error)
    render json: { error: error.message }, status: :bad_request
  end
end
