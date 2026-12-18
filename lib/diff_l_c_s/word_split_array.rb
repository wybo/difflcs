# frozen_string_literal: true

module DiffLCS
  # An array of the words of a text.
  #
  # Words are html-tags, groups of word-characters, or groups of anything
  # else (like whitespace and punctuation), so joining the array always
  # gives back the original text.
  class WordSplitArray < Array
    # Used as a separator, always a word by itself
    SEPARATOR = "\031"

    # Matches html-tags, groups of non-word-characters and SEPARATORs
    SPLIT_RE = %r{</?[[:word:]]+>|[^[:word:]</>#{SEPARATOR}]+|#{SEPARATOR}}

    # Splits the words, and treats whitespace correctly.
    def initialize(text)
      super()
      old_end = 0
      text.scan(SPLIT_RE) do |literal|
        match = Regexp.last_match
        push(text[old_end...match.begin(0)]) if match.begin(0) > old_end
        push(literal)
        old_end = match.end(0)
      end
      push(text[old_end..]) if old_end < text.size
    end

    # Translates word-positions to character-positions.
    def translate_to_pos(positions)
      offsets = each_with_object([0]) { |word, sums| sums << (sums.last + word.size) }
      PositionRange::List.new(
        positions.map { it.new_dup(offsets[it.begin], offsets[it.end]) }
      )
    end
  end
end
