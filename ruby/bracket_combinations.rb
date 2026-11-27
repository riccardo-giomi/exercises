# Coderbyte — Bracket Matcher (slightly modified)
# https://coderbyte.com/information/Bracket%20Matcher
#
# bracket_combinations(num) takes an integer num >= 0 and returns how many
# valid (balanced) strings can be built from num pairs of parentheses.
#
#   num = 3  =>  ()()()  ()(())  (())()  ((()))  (()())  =>  5
#
# Decision taken here for the case Coderbyte leaves unspecified:
# - num = 0 returns 1: the empty string is the one way to arrange zero pairs.
#

require "minitest/autorun"

def bracket_combinations(num)
  # Decompose the brackets according to what's usually called a "root
  # decomposition": `(A)B`, as it guarantees that every valid string splits
  # this way and in only one way. Nothing is missed, nothing is counted twice.
  #
  # The decomposition "burns" a bracket pair, then the `n - 1` remaining
  # brackets pairs will be divided in `i` pairs in A and `n - 1 - i` pairs
  # in B, there can be 0 pairs in either A or B.
  #
  # If C(k) is the number of strings with valid strings with k pairs (Catalan
  # number), we get a count of  C(i) for A and C(n-1-i) for B.
  # The final count for this specific discrimination is C(i) * C(n-1-i), as
  # every pair combination of A goes with every combination of B.
  #
  # We sum the counts for all `i`s from 0 to n - 1. This formula is called the
  # Catalan recurrence.

  # Built directly as a "memo" Hash, so memoization is clear and evident.
  memo = Hash.new do |h, n|
    # Remember that you actually need to do the assignment, the block returns
    # the "default value" for n, but does not automatically assign it in
    # here!
    #
    # Not intuitive but 0 -> 1 is the "default" for the Catalan recurrence.
    h[n] = n.zero? ? 1 : (0...n).sum { |i| h[i] * h[n - 1 - i] }
  end

  memo[num]
end

class BracketCombinationsTest < Minitest::Test
  # --- Coderbyte-style examples ---
  def test_example_from_statement
    assert_equal 5, bracket_combinations(3)
  end

  def test_example_1
    assert_equal 2, bracket_combinations(2)
  end

  # --- edge cases ---
  def test_zero_pairs
    # decision: the empty string counts as one combination (see header)
    assert_equal 1, bracket_combinations(0)
  end

  def test_one_pair
    assert_equal 1, bracket_combinations(1)
  end

  # --- cases that catch wrong recurrences ---
  def test_four_pairs
    # an "add a pair left/right/around the previous ones" approach also gets
    # 14 here, but only because a missed string and a double count cancel out
    assert_equal 14, bracket_combinations(4)
  end

  def test_five_pairs
    # the same approach gives 41 here: it misses strings like (())()(())
    assert_equal 42, bracket_combinations(5)
  end

  def test_ten_pairs
    assert_equal 16_796, bracket_combinations(10)
  end

  # --- larger inputs (speed and number size) ---
  def test_large_input_runs_fast
    # plain recursion with no memo takes far too long here
    assert_equal 6_564_120_420, bracket_combinations(20)
  end

  def test_larger_than_64_bit
    # C(36) no longer fits in a signed 64-bit integer. Ruby switches to big
    # integers on its own; in many other languages this would overflow.
    assert_equal 11_959_798_385_860_453_492, bracket_combinations(36)
  end
end
