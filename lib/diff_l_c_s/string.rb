# frozen_string_literal: true

require_relative "../diff_l_c_s"

# Adds diff and word_diff to all strings, see DiffLCS
class String
  include DiffLCS
end
