class AuthController < ApplicationController
  def login
    render json: { message: "Login unsuccessful" }, status: 401
  end
end
