# Coderbyte — Min Window Substring (slightly modified).
# https://coderbyte.com/editor/Min%20Window%20Substring:Ruby
#
# Given an array of two strings [N, K], return the smallest substring of N that
# contains every character of K, counting repeats: K = "aaf" requires a
# substring with at least two "a"s and one "f". The order of the characters
# doesn't matter.
#
# Coderbyte guarantees that an answer always exists. Decisions taken here for
# the cases Coderbyte leaves unspecified:
#   - if several minimal windows exist, return the leftmost one
#   - if no window exists, return ""

require "minitest/autorun"
require "timeout"

class Candidate
  Window = Data.define(:start, :length) do 
    def shortest(other)
      return self if other.length.nil?
      length < other.length ? self : other
    end

    def apply(string)
      return "" if start.nil?
      string[start, length]
    end
  end

  def initialize(needle)
    raise ArgumentError, "Invalid needle" if needle.empty?

    @start = 0
    @length = 0
    @need = needle.chars.tally
    @have = Hash.new(0)
    @missing = needle.length
  end

  def start = @start

  def valid? = @missing == 0
  def invalid? = !valid?

  def needs?(char) = @need.key?(char)

  def strictly_needs?(char)
    return false unless needs?(char)
    @need[char] - @have[char] == 0
  end

  def add_right(char)
    @length += 1
    if needs?(char)
      @have[char] += 1
      @missing -= 1 if @have[char] <= @need[char]
    end
  end

  def remove_left(char)
    @start += 1
    @length -= 1

    if needs?(char)
      @have[char] -= 1
      @missing += 1 if @have[char] < @need[char]
    end
  end

  def shortest(other) = Window.new(start: @start, length: @length).shortest(other)
end

def min_window_substring(str_arr)
  haystack, needle = str_arr

  return "" if haystack.empty? || needle.empty?

  size = haystack.length

  # Keep best start and best length
  best = Candidate::Window[nil, nil]

  right = -1
  candidate = Candidate.new(needle)

  # Until we have grown off the haystack
  loop do
    # Until the end or we have a valid candidate
    while right < size - 1 && candidate.invalid?
      # Grow right
      right += 1

      # Give the character to the candidate
      candidate.add_right(haystack[right])
    end

    # Are we done (max growth and not a valid candidate)?
    break if candidate.invalid?
    best = candidate.shortest(best)

    # While we still have a valid candidate
    while candidate.valid?
      char = haystack[candidate.start]
      # Do we lose a character we need if we shrink left one?
      if candidate.strictly_needs?(char)
        # In this case this is a valid candidate before actually shrinking
        best = candidate.shortest(best)
      end
      candidate.remove_left(char)
    end
  end

  best.apply(haystack)
end

class MinWindowSubstringTest < Minitest::Test
  # --- Coderbyte-style examples ---
  def test_example_1
    assert_equal "aksfaje", min_window_substring(["ahffaksfajeeubsne", "jefaa"])
  end

  def test_example_2
    assert_equal "affhkkse", min_window_substring(["aaffhkksemckelloe", "fhea"])
  end

  def test_example_3
    assert_equal "dae", min_window_substring(["aaabaaddae", "aed"])
  end

  def test_example_4
    assert_equal "aabd", min_window_substring(["aabdccdbcacd", "aad"])
  end

  # --- adversarial ---
  def test_repeated_char_needs_multiplicity
    # "af" at index 0 has one "a"; the window must stretch to the second one
    assert_equal "afba", min_window_substring(["afbaxx", "aaf"])
  end

  def test_whole_string_is_the_answer
    assert_equal "abc", min_window_substring(["abc", "cba"])
  end

  def test_single_char_k
    assert_equal "y", min_window_substring(["xyzy", "y"])
  end

  def test_empty_k
    # nothing needed: the empty substring wins (guarded, this used to hang)
    result = Timeout.timeout(1) { min_window_substring(["abc", ""]) }
    assert_equal "", result
  end

  def test_tie_returns_leftmost
    assert_equal "ab", min_window_substring(["abxba", "ab"])
  end

  def test_extra_copies_in_window_dont_count_twice
    # the "a"s at the start are surplus; the window must still reach the "b"
    assert_equal "ab", min_window_substring(["aaaab", "ab"])
  end

  def test_best_window_is_after_a_worse_one
    assert_equal "bca", min_window_substring(["axxxbcab", "abc"])
  end

  def test_no_window_exists
    assert_equal "", min_window_substring(["aab", "aaa"])
  end

  # --- randomized check against a brute-force solution ---
  def brute_force(n, k)
    need = k.chars.tally
    (1..n.size).each do |len|
      (0..n.size - len).each do |start|
        window = n[start, len].chars.tally
        return n[start, len] if need.all? { |ch, cnt| window.fetch(ch, 0) >= cnt }
      end
    end
    ""
  end

  def test_stress_against_brute_force
    500.times do
      n = Array.new(rand(1..20)) { "abc".chars.sample }.join
      k = Array.new(rand(1..4)) { "abc".chars.sample }.join
      assert_equal brute_force(n, k), min_window_substring([n, k]),
        "failed for #{[n, k].inspect}"
    end
  end
end
