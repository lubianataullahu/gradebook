module Semester
  ORDER = { "win" => 0, "spr" => 1, "sum" => 2, "fal" => 3 }.freeze
  FORMAT = /\A(win|spr|sum|fal)[a-z]*\s+(\d{2}|\d{4})\z/i

  def self.valid?(text)
    text.to_s.strip.match?(FORMAT)
  end

  def self.rank(text)
    m = text.to_s.strip.match(FORMAT)
    return 0 unless m
    year = m[2].to_i
    year += 2000 if year < 100
    year * 10 + ORDER[m[1].downcase]
  end

  def self.last(count, semesters)
    semesters.uniq.sort_by { |s| rank(s) }.last(count)
  end
end
