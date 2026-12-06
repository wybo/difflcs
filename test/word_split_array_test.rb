# frozen_string_literal: true

require_relative "test_helper"

class WordSplitArrayTest < Minitest::Test
  ### Initialization

  def test_initialize
    assert_equal ["boo", " ", "ba", " ", "bol"], DiffLCS::WordSplitArray.new("boo ba bol")
    assert_equal ["boo", " ", "ba", "   ", "bol"], DiffLCS::WordSplitArray.new("boo ba   bol")
    assert_equal ["boo", ". ", "ba", " ", "bol"], DiffLCS::WordSplitArray.new("boo. ba bol")
    assert_equal [" ", "boo", ". ", "ba", " ", "bol"], DiffLCS::WordSplitArray.new(" boo. ba bol")
    assert_equal ["boo", ". ", "ba", " ", "bol", " "], DiffLCS::WordSplitArray.new("boo. ba bol ")
    assert_equal [" ", "boo", ". ", "ba", " ", "bol", " "], DiffLCS::WordSplitArray.new(" boo. ba bol ")
    assert_equal [" ", "boo", ". ", "<ba>", " ", "</bol>", " "],
                 DiffLCS::WordSplitArray.new(" boo. <ba> </bol> ")
    assert_equal [" ", "boo", ". ", "<ba>", "moma", "</bol>", " "],
                 DiffLCS::WordSplitArray.new(" boo. <ba>moma</bol> ")
    assert_equal ["boo", " ", DiffLCS::WordSplitArray::SEPARATOR, " ", "ba", " ", "bol"],
                 DiffLCS::WordSplitArray.new("boo #{DiffLCS::WordSplitArray::SEPARATOR} ba bol")
  end

  ### Methods

  def test_translate_to_pos
    # normal
    assert_equal PositionRange::List.from_s("0,3:3,4:4,6:6,9:9,12"),
                 DiffLCS::WordSplitArray.new("boo ba   bol").translate_to_pos(
                   PositionRange::List.from_s("0,1:1,2:2,3:3,4:4,5")
                 )

    # scrambled
    assert_equal PositionRange::List.from_s("3,4:0,3"),
                 DiffLCS::WordSplitArray.new("boo ").translate_to_pos(
                   PositionRange::List.from_s("1,2:0,1")
                 )

    # ends with space
    assert_equal PositionRange::List.from_s("0,3:3,4:4,7:7,8"),
                 DiffLCS::WordSplitArray.new("boo baa ").translate_to_pos(
                   PositionRange::List.from_s("0,1:1,2:2,3:3,4")
                 )

    # starts with space
    assert_equal PositionRange::List.from_s("0,1:1,4:4,5:5,8"),
                 DiffLCS::WordSplitArray.new(" boo baa").translate_to_pos(
                   PositionRange::List.from_s("0,1:1,2:2,3:3,4")
                 )
  end

  ### Edge cases

  def test_initialize_edge_cases
    assert_empty DiffLCS::WordSplitArray.new("")
    assert_equal ["word"], DiffLCS::WordSplitArray.new("word")
    assert_equal ["   "], DiffLCS::WordSplitArray.new("   ")
    assert_equal ["a", "\n\t ", "b"], DiffLCS::WordSplitArray.new("a\n\t b")
    assert_equal ["snake_case", "-", "word2"], DiffLCS::WordSplitArray.new("snake_case-word2")
    assert_equal ["日本", " ", "語"], DiffLCS::WordSplitArray.new("日本 語")
    assert_equal ["café", " ", "über", "!"], DiffLCS::WordSplitArray.new("café über!")
    assert_equal [DiffLCS::WordSplitArray::SEPARATOR] * 2,
                 DiffLCS::WordSplitArray.new(DiffLCS::WordSplitArray::SEPARATOR * 2)
  end

  def test_joining_gives_back_the_text
    ["boo ba bol", " boo. <ba>moma</bol> ", "a < b > c </ d>", "<<b>>", "x<y", "1/2 #3",
     "tabs\tand\nnewlines", "a#{DiffLCS::WordSplitArray::SEPARATOR}b", "<br/>", "</>"].each do |text|
      assert_equal text, DiffLCS::WordSplitArray.new(text).join, "for #{text.inspect}"
    end
  end

  def test_does_not_change_the_text
    text = "boo ba bol"

    DiffLCS::WordSplitArray.new(text.freeze)

    assert_equal "boo ba bol", text
  end

  def test_translate_to_pos_edge_cases
    words = DiffLCS::WordSplitArray.new("boo ba")

    assert_equal PositionRange::List.new, words.translate_to_pos(PositionRange::List.new)
    assert_equal PositionRange::List.from_s("0,6"), words.translate_to_pos(PositionRange::List.from_s("0,3"))
    assert_equal PositionRange::List.from_s("3,3"), words.translate_to_pos(PositionRange::List.from_s("1,1"))

    # attributes are maintained
    translated = words.translate_to_pos(PositionRange::List.from_s("2,3", kind: :word))

    assert_equal :word, translated.first.kind
    assert_equal "ba", "boo ba"[translated.first]
  end
end
