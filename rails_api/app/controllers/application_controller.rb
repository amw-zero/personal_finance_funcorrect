class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  before_action :require_same_origin_for_writes, if: -> { Rails.env.production? }

  private

  def require_same_origin_for_writes
    return if request.get? || request.head? || request.options?
    return if request.headers['Origin'] == ENV.fetch('APP_ORIGIN')

    head :forbidden
  end

  def not_found
    render json: { type: :error, message: 'Not found' }, status: :not_found
  end
end
