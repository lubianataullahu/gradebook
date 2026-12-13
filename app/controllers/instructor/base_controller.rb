module Instructor
  class BaseController < ApplicationController
    before_action :require_instructor
  end
end
