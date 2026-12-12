require "test_helper"

class SeasonTest < ActiveSupport::TestCase
  test "Christmas runs from 12 to 27 December" do
    assert_nil Season.on(Date.new(2026, 12, 11))
    assert Season.on(Date.new(2026, 12, 12)).christmas?
    assert Season.on(Date.new(2026, 12, 25)).christmas?
    assert Season.on(Date.new(2026, 12, 27)).christmas?
  end

  test "the new year runs from 28 December to 2 January" do
    assert Season.on(Date.new(2026, 12, 28)).new_year?
    assert Season.on(Date.new(2026, 12, 31)).new_year?
    assert Season.on(Date.new(2027, 1, 1)).new_year?
    assert Season.on(Date.new(2027, 1, 2)).new_year?
    assert_nil Season.on(Date.new(2027, 1, 3))
  end

  test "comes back every year" do
    assert Season.on(Date.new(2031, 12, 20)).christmas?
    assert Season.on(Date.new(2032, 1, 1)).new_year?
  end

  test "has none the rest of the year" do
    [ Date.new(2026, 1, 12), Date.new(2026, 6, 15), Date.new(2026, 11, 30), Date.new(2026, 12, 1) ].each do |date|
      assert_nil Season.on(date), "#{date} has a season"
    end
  end
end
