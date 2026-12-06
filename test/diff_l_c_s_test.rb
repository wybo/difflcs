# frozen_string_literal: true

require_relative "test_helper"

require "diff_l_c_s/string"

class DiffLCSTest < Minitest::Test
  ### Class methods

  def test_diff
    similar = ["This is the first small diff test. Isn't it nice ? "]
    old_chunk_arr = similar.dup
    new_chunk_arr = [similar[0], "Yes it is! Look! It works."]
    do_diff_test(similar, old_chunk_arr, new_chunk_arr)

    similar = [
      "We are now really into testing ",
      " of hand-written - or is it typed ? - texts ",
      " diffing (finding differences between two rows) "
    ]
    old_chunk_arr = [similar[0], "the sound process of", similar[2],
                     "beauties of wizzardly", similar[1], "~"]
    new_chunk_arr = [similar[0], "all of it. We are happy with our world",
                     similar[1], "&", similar[2], "="]
    do_diff_test(similar, old_chunk_arr, new_chunk_arr)
  end

  def test_word_diff
    similar = ["This is the first small diff test. Isn't it nice ? "]
    old_chunk_arr = similar.dup
    new_chunk_arr = [similar[0], "Yes it is! Look! It works."]
    do_word_diff_test(similar, old_chunk_arr, new_chunk_arr)

    similar = [
      "We are now really into testing ",
      " of hand-written - or is it typed ? - texts ",
      " diffing (finding differences between two rows) "
    ]
    old_chunk_arr = [similar[0], "the sound process of", similar[2],
                     "beauties of wizzardly", similar[1]]
    new_chunk_arr = [similar[0], "all of it. We are happy with our world",
                     similar[1], "Und", similar[2]]
    do_word_diff_test(similar, old_chunk_arr, new_chunk_arr)
  end

  def test_longest_common_sub_strings
    old_arr = "abcde".chars
    new_arr = "acdbe".chars

    diff_hash = DiffLCS.longest_common_sub_strings(old_arr, new_arr)

    assert_equal PositionRange.new(2, 4),
                 diff_hash[:matched_old].first
    assert_equal PositionRange.new(1, 3),
                 diff_hash[:matched_new].first

    old_arr = "aaaaablabbbbbbccccc".chars
    new_arr = "aaaaakbbbbbbk".chars

    assert_equal({ matched_old: PositionRange::List.from_s("8,14:0,5"),
                   matched_new: PositionRange::List.from_s("6,12:0,5") },
                 DiffLCS.longest_common_sub_strings(old_arr, new_arr))
  end

  def test_string
    assert_equal({ matched_old: PositionRange::List.from_s("0,2:5,9:2,4"),
                   matched_new: PositionRange::List.from_s("0,2:3,7:7,9") },
                 "123456789".diff("120678934"))
  end

  ### Test helpers

  def do_diff_test(similar_chunk_arr, old_chunk_arr, new_chunk_arr)
    old = old_chunk_arr.join
    new = new_chunk_arr.join
    old_arr = old.chars
    new_arr = new.chars
    target_matched_old =
      get_position_range_list_for_ranges_of_in(
        similar_chunk_arr, old
      )
    target_matched_new =
      get_position_range_list_for_ranges_of_in(
        new_chunk_arr - (new_chunk_arr - similar_chunk_arr), new
      )

    assert_equal({ matched_old: target_matched_old,
                   matched_new: target_matched_new },
                 DiffLCS.diff(old_arr, new_arr, minimum_lcs_size: 15))
  end

  def do_word_diff_test(similar_chunk_arr, old_chunk_arr, new_chunk_arr)
    old = old_chunk_arr.join
    new = new_chunk_arr.join
    target_matched_old =
      get_position_range_list_for_ranges_of_in(
        similar_chunk_arr, old
      )
    target_matched_new =
      get_position_range_list_for_ranges_of_in(
        new_chunk_arr - (new_chunk_arr - similar_chunk_arr), new
      )

    assert_equal({ matched_old: target_matched_old,
                   matched_new: target_matched_new },
                 DiffLCS.word_diff(old, new, minimum_lcs_size: 3))
  end

  def get_position_range_list_for_ranges_of_in(substrings, string)
    p_r_l = PositionRange::List.new
    substrings.each do |substring|
      pos = string.index(substring)
      raise StandardError, " Substring not found" unless pos

      p_r_l.push(PositionRange.new(pos, pos + substring.size))
    end
    p_r_l
  end

  ### Edge cases

  def empty_diff
    { matched_old: PositionRange::List.new, matched_new: PositionRange::List.new }
  end

  def test_diff_with_empty_and_unrelated_input
    assert_equal empty_diff, DiffLCS.diff([], [])
    assert_equal empty_diff, DiffLCS.diff(%w[a b], [])
    assert_equal empty_diff, DiffLCS.diff([], %w[a b])
    assert_equal empty_diff, DiffLCS.diff(%w[a b], %w[c d])
    assert_equal empty_diff, DiffLCS.word_diff("", "")
    assert_equal empty_diff, "".diff("abc")
  end

  def test_diff_returns_lists
    diff = DiffLCS.diff("123456789".chars, "120678934".chars)

    assert_instance_of PositionRange::List, diff[:matched_old]
    assert_instance_of PositionRange::List, diff[:matched_new]
    assert_instance_of PositionRange::List, DiffLCS.diff([], [])[:matched_new]
    assert_equal %i[matched_old matched_new], diff.keys
  end

  def test_diff_of_identical_input
    text = "exactly the same"

    assert_equal({ matched_old: PositionRange::List.from_s("0,16"),
                   matched_new: PositionRange::List.from_s("0,16") }, text.diff(text))
    assert_equal({ matched_old: PositionRange::List.from_s("0,16"),
                   matched_new: PositionRange::List.from_s("0,16") }, text.word_diff(text))
  end

  def test_diff_matches_correspond
    old = "the quick brown fox jumps over the lazy dog"
    new = "the lazy dog jumps over the quick brown fox"
    diff = old.diff(new, minimum_lcs_size: 2)

    assert_equal diff[:matched_old].size, diff[:matched_new].size
    diff[:matched_old].zip(diff[:matched_new]).each do |in_old, in_new|
      assert_equal old[in_old], new[in_new]
    end
    # sorted by position in the new text, and not overlapping
    assert_equal diff[:matched_new].sort, diff[:matched_new]
    assert_equal diff[:matched_new].range_size, diff[:matched_new].line_up_overlaps.merge_adjacents.range_size
    diff[:matched_new].each_cons(2) { |a, b| assert_operator a.end, :<=, b.begin }
  end

  def test_diff_works_on_arrays_of_anything
    assert_equal({ matched_old: PositionRange::List.from_s("1,3"),
                   matched_new: PositionRange::List.from_s("0,2") },
                 DiffLCS.diff([1, :b, nil, 4.5], [:b, nil, "x"]))
  end

  def test_diff_does_not_change_its_input
    old = "abcde".chars.freeze
    new = "cdeab".chars.freeze

    assert_equal({ matched_old: PositionRange::List.from_s("2,5:0,2"),
                   matched_new: PositionRange::List.from_s("0,3:3,5") }, DiffLCS.diff(old, new))
  end

  def test_minimum_lcs_size
    old = "abcXdef".chars
    new = "defYabc".chars

    assert_equal 2, DiffLCS.diff(old, new, minimum_lcs_size: 2)[:matched_old].size
    # common substrings have to be longer than the minimum
    assert_equal empty_diff, DiffLCS.diff(old, new, minimum_lcs_size: 3)
    assert_equal empty_diff, DiffLCS.diff(old, new, minimum_lcs_size: 100)
  end

  def test_repeated_elements_are_only_matched_once
    diff = "aaaa".diff("aa")

    assert_equal 2, diff[:matched_old].range_size
    assert_equal PositionRange::List.from_s("0,2"), diff[:matched_new]

    diff = "ab".diff("abab")

    assert_equal PositionRange::List.from_s("0,2"), diff[:matched_old]
    assert_equal 2, diff[:matched_new].range_size
  end

  def test_longest_common_sub_strings_are_sorted_by_size
    lcs = DiffLCS.longest_common_sub_strings("abXcdefYghi".chars, "ghiZcdefWab".chars)

    assert_equal [4, 3, 2], lcs[:matched_old].map(&:size)
    assert_equal PositionRange::List.from_s("3,7:8,11:0,2"), lcs[:matched_old]
    assert_equal PositionRange::List.from_s("4,8:0,3:9,11"), lcs[:matched_new]
  end

  def test_word_diff_edge_cases
    # moved words, with positions in characters
    assert_equal({ matched_old: PositionRange::List.from_s("6,11:5,6:0,5"),
                   matched_new: PositionRange::List.from_s("0,5:5,6:6,11") },
                 "hello world".word_diff("world hello"))

    # words are not matched partially
    assert_equal empty_diff, "hello".word_diff("hell")

    # html tags are words
    diff = "<b>bold</b> text".word_diff("<i>bold</i> text")

    assert_equal PositionRange::List.from_s("3,7:11,16"), diff[:matched_old]

    # multibyte characters
    assert_equal({ matched_old: PositionRange::List.from_s("0,4"),
                   matched_new: PositionRange::List.from_s("2,6") },
                 "日本 語".word_diff("新 日本 語", minimum_lcs_size: 1))
  end

  def test_string_methods_are_only_added_when_required
    assert_includes String.ancestors, DiffLCS
    assert_respond_to "abc", :word_diff
    refute_respond_to :abc, :diff
  end

  def test_large_input
    old = Array.new(400) { |i| "word#{i % 37}" }
    new = old.rotate(150)
    diff = DiffLCS.diff(old, new, minimum_lcs_size: 5)

    assert_equal 400, diff[:matched_new].range_size
    assert_equal PositionRange::List.from_s("150,400:0,150"), diff[:matched_old]
  end
end
