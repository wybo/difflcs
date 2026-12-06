# frozen_string_literal: true

require_relative "test_helper"

class CounterTest < Minitest::Test
  ### Initialization

  def test_initialize
    c = DiffLCS::Counter.new(1, 2)

    assert_equal 1, c.step_size
  end

  ### Methods

  def test_step_up_in_old_and_in_new
    c = DiffLCS::Counter.new(5, 80)

    assert_equal PositionRange.new(5, 6), c.in_old
    assert_equal PositionRange.new(80, 81), c.in_new

    c2 = DiffLCS::Counter.new(5, 80)
    c2.step_up
    c2.step_up

    assert_equal PositionRange.new(5, 8), c2.in_old
    assert_equal PositionRange.new(80, 83), c2.in_new
  end

  def test_size_in_old_and_in_new_assignment
    c = DiffLCS::Counter.new(5, 80)
    5.times do
      c.step_up
    end

    assert_equal 6, c.size
    c.in_old = PositionRange.new(5, 9)

    assert_equal 4, c.size
    assert_equal PositionRange.new(80, 84), c.in_new

    c2 = DiffLCS::Counter.new(5, 80)
    3.times do
      c2.step_up
    end

    assert_equal 4, c2.size
    c2.in_new = PositionRange.new(80, 82)

    assert_equal 2, c2.size
    assert_equal PositionRange.new(5, 7), c2.in_old

    c3 = DiffLCS::Counter.new(5, 80)
    4.times do
      c3.step_up
    end

    assert_equal 5, c3.size

    c3.in_new = PositionRange.new(80, 82)

    assert_equal 2, c3.size
    assert_equal PositionRange.new(5, 7), c3.in_old

    c3.in_old = PositionRange.new(6, 7)

    assert_equal 1, c3.size
    assert_equal PositionRange.new(81, 82), c3.in_new
  end

  def test_step_size
    c = DiffLCS::Counter.new(1, 5)

    assert_equal 1, c.step_size
    c.step_up

    assert_equal 2, c.step_size
  end

  def test_comparison
    c1 = DiffLCS::Counter.new(5, 80)
    c2 = DiffLCS::Counter.new(15, 90)

    c1.step_up

    assert_operator c1, :>, c2

    # cause of no step_ups after in_old => size => comparing
    c2 = DiffLCS::Counter.new(15, 90)
    c2.step_up
    c2.step_up

    assert_operator c1, :<, c2
  end

  ### Edge cases

  def test_step_up_returns_the_counter
    c = DiffLCS::Counter.new(0, 0)

    assert_same c, c.step_up
    assert_equal 3, c.step_up.step_size
  end

  def test_emptying
    c = DiffLCS::Counter.new(5, 80)
    c.step_up

    assert_equal 2, c.size
    c.in_old = nil

    assert_equal 0, c.size
    # the step size stays what it was
    assert_equal 2, c.step_size

    c2 = DiffLCS::Counter.new(5, 80)
    c2.in_new = nil

    assert_equal 0, c2.size
  end

  def test_shrinking_from_the_front
    c = DiffLCS::Counter.new(10, 50)
    4.times { c.step_up }
    c.in_old = PositionRange.new(12, 15)

    assert_equal PositionRange.new(52, 55), c.in_new
    assert_equal 3, c.size

    c.in_new = PositionRange.new(54, 55)

    assert_equal PositionRange.new(14, 15), c.in_old
    assert_equal 1, c.size
  end

  def test_sorting
    counters = [3, 1, 2].map do |size|
      DiffLCS::Counter.new(0, 0).tap { |c| (size - 1).times { c.step_up } }
    end

    assert_equal [1, 2, 3], counters.sort.map(&:size)
    assert_equal 3, counters.max.size
    assert_equal DiffLCS::Counter.new(1, 2), DiffLCS::Counter.new(3, 4)
  end
end
