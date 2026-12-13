module Student
  class BaseController < ApplicationController
    before_action :require_student
  end
end
