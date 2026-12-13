module ApplicationHelper
  def percent(weight)
    number_to_percentage(weight * 100, precision: 1, strip_insignificant_zeros: true)
  end
end
