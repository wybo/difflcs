# frozen_string_literal: true

#--#
# Copyright: (c) 2006-2026 Wybo Wiersma <mail@wybowiersma.net>
#
# MIT Licensed
#++#

require "position_range"
require_relative "diff_l_c_s/version"
require_relative "diff_l_c_s/counter"
require_relative "diff_l_c_s/word_split_array"

# A reasonably fast diff algorithm using longest common substrings that can
# also detect text that has moved.
#
# Can be included, to add diff and word_diff to strings (as is done when
# 'diff_l_c_s/string' is required).
module DiffLCS
  class << self
    # Diffs the old array with the new array and returns a hash containing:
    #
    # <tt>:matched_old</tt> = the position-ranges in the old array for the
    #     places where the new matches the old.
    # <tt>:matched_new</tt> = the position-ranges in the new array for the
    #     places where the new matches the old, sorted by position.
    #
    # The ranges in both lists correspond: the first range in matched_old
    # contains the same elements as the first range in matched_new, etc.
    #
    # Valid options are:
    # * <tt>minimum_lcs_size</tt> = common substrings have to be longer than
    #   this to be matched
    def diff(old_arr, new_arr, minimum_lcs_size: 0)
      lcs = longest_common_sub_strings(old_arr, new_arr, minimum_lcs_size:)
      matched_old, matched_new = lcs[:matched_old].zip(lcs[:matched_new]).sort_by(&:last).transpose

      { matched_old: PositionRange::List.new(matched_old.to_a),
        matched_new: PositionRange::List.new(matched_new.to_a) }
    end

    # Diffs the words of the old string with those of the new string, see
    # diff. The returned position-ranges point to characters.
    #
    # Words are html-tags, groups of word-characters, or groups of anything
    # else (like whitespace and punctuation).
    def word_diff(old_string, new_string, **)
      old_words = WordSplitArray.new(old_string)
      new_words = WordSplitArray.new(new_string)
      diff = diff(old_words, new_words, **)

      { matched_old: old_words.translate_to_pos(diff[:matched_old]),
        matched_new: new_words.translate_to_pos(diff[:matched_new]) }
    end

    # Returns a hash with two PositionRange::Lists (<tt>:matched_old</tt> and
    # <tt>:matched_new</tt>) containing pointers to the Longest Common
    # Substrings (not Subsequences) of the arrays, or with empty lists if
    # none were found.
    #
    # Valid options are:
    # * <tt>minimum_lcs_size</tt> = common substrings have to be longer than
    #   this to be matched
    #
    # The returned lists are sorted by LCS-size, largest first.
    def longest_common_sub_strings(old_arr, new_arr, minimum_lcs_size: 0)
      counters = common_sub_string_counters(old_arr, new_arr)
      counters.select! { it.step_size > minimum_lcs_size }

      in_old = PositionRange::List.new
      in_new = PositionRange::List.new
      # takes the largest one each time, and removes what it covers from the
      # others
      while (largest = counters.sort!.pop)
        counters.reject! do |counter|
          counter.in_old -= largest.in_old if counter.in_old.overlap?(largest.in_old)
          counter.in_new -= largest.in_new if counter.in_new.overlap?(largest.in_new)
          counter.size <= minimum_lcs_size
        end
        in_old << largest.in_old
        in_new << largest.in_new
      end

      { matched_old: in_old, matched_new: in_new }
    end

    private

    # Returns a Counter for every common substring of the two arrays that
    # cannot be extended further to the left.
    def common_sub_string_counters(old_arr, new_arr)
      new_positions = Hash.new { |hash, element| hash[element] = [] }
      new_arr.each_with_index { |element, new_i| new_positions[element] << new_i }

      counters = []
      previous_row = {}
      old_arr.each_with_index do |element, old_i|
        row = {}
        new_positions.fetch(element, []).each do |new_i|
          if (counter = previous_row[new_i - 1])
            row[new_i] = counter.step_up
          else
            counters << (row[new_i] = Counter.new(old_i, new_i))
          end
        end
        previous_row = row
      end
      counters
    end
  end

  # Diffs the characters of self with those of other, see DiffLCS.diff
  def diff(other, **) = DiffLCS.diff(chars, other.chars, **)

  # Diffs the words in self with those in other, see DiffLCS.word_diff
  def word_diff(other, **) = DiffLCS.word_diff(self, other, **)
end
