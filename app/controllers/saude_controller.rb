class SaudeController < ApplicationController
  def show
    ActiveRecord::Base.connection.execute("SELECT 1")
    render json: { status: "ok" }
  rescue StandardError
    render json: { status: "erro" }, status: :service_unavailable
  end
end
