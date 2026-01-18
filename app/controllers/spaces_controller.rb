class SpacesController < ApplicationController
  layout "minimal"
  before_action :require_authentication

  def index
    @spaces = current_user.spaces
  end
end
