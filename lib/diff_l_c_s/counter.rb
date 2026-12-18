# frozen_string_literal: true

module DiffLCS
  # Counts the size of a common substring while it is being discovered, and
  # points to its positions in the old and the new array afterwards.
  class Counter
    include Comparable

    # Creates a new counter and sets the initial positions and size
    def initialize(old_i, new_i)
      @in_old_begin = old_i
      @in_new_begin = new_i
      @size = 1
      @empty = false
    end

    # Increases the size
    def step_up
      @size += 1
      self
    end

    # Returns the PositionRange for the range in the old array.
    #
    # NOTE: No step_up's possible anymore after this method has been called.
    def in_old
      @in_old ||= PositionRange.new(@in_old_begin, @in_old_begin + @size)
    end

    # Returns the PositionRange for the range in the new array.
    #
    # NOTE: No step_up's possible anymore after this method has been called.
    def in_new
      @in_new ||= PositionRange.new(@in_new_begin, @in_new_begin + @size)
    end

    # Sets the in_old PositionRange, and updates the in_new too
    #
    # If new_in_old is nil, the counter is set empty
    #
    # NOTE: Assumed to be smaller than before, and not moved.
    def in_old=(new_in_old)
      if new_in_old
        @in_new = adjust(in_new, in_old, new_in_old)
        @in_old = new_in_old
      else
        @empty = true
      end
    end

    # Sets the in_new PositionRange, and updates the in_old too
    #
    # If new_in_new is nil, the counter is set empty
    #
    # NOTE: Assumed to be smaller than before, and not moved.
    def in_new=(new_in_new)
      if new_in_new
        @in_old = adjust(in_old, in_new, new_in_new)
        @in_new = new_in_new
      else
        @empty = true
      end
    end

    # Faster than size, but only tells the size to which was stepped.
    def step_size = @size

    # Returns the size of this Counter
    def size = @empty ? 0 : in_old.size

    # Compares its own size with the size of the other
    def <=>(other) = size <=> other.size

    private

    # Helper for in_new= and in_old=
    #
    # Applies the change from other_old to other_new to the range to_set.
    def adjust(to_set, other_old, other_new)
      if other_new.end < other_old.end
        to_set.new_dup(to_set.begin, to_set.end - (other_old.end - other_new.end))
      else
        to_set.new_dup(to_set.begin + (other_new.begin - other_old.begin), to_set.end)
      end
    end
  end
end
