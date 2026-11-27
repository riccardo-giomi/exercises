# Coderbyte — Tree Constructor (slightly modified)
# https://coderbyte.com/editor/Tree%20Constructor:Ruby
#
# tree_constructor(str_arr) takes an array of strings, each a pair "(i1,i2)"
# meaning: i1 is a child of i2. Return the string "true" if the pairs form a
# valid binary tree, "false" otherwise. All integers are unique node values.
#
#   ["(1,2)", "(2,4)", "(7,2)"]  forms   4
#                                       /
#                                      2
#                                     / \
#                                    1   7      => "true"
#
# Note: Coderbyte's "proper" binary tree just means "binary tree" (every node
# has at most two children). It does NOT mean "full" (0 or 2 children): node 4
# above has a single child and the answer is still "true".
# Pairs don't say left or right, so that doesn't matter.
#
# Extra to the Coderbyte exercise:
#  1. a single pair with child == parent is acceptable as it is the only way to
#     describe a single node tree. If not alone then it makes the method return
#     "false"
#  2. returns "false" for an empty array
#  3. raises ArgumentError for malformed pair strings
#
require "minitest/autorun"

PAIR = /\A\(\s*(\d+)\s*,\s*(\d+)\s*\)\z/.freeze

# A "proper binary tree" requires 4 conditions:
#
# 1. it has one and only one root
# 2. every node can have at most one parent (root is the one with zero)
# 3. every node can have at most two children (duh!)
# 4. every node is reachable from the root
def tree_constructor(str_arr)

  # [] describes an invalid tree.
  return "false" if str_arr.empty?

  # Build a map from child to parent.
  #
  # An array would work when nodes can efficiently be represented as Array
  # indexes (so the index is the node, the value for that index is the parent).
  # The nil value or a special value would represent the root node.
  #
  # Not here, as we have gaps: we will use a Hash where keys are the children
  # and the value is the parent. Root does not appear as a key, so
  # parents[root] -> nil.
  parents = {}
  # To make checking #3 faster we keep the count of children per parent as we
  # fill `parents`.
  children_count = Hash.new(0)

  # We can now fill parents, and take the opportunity to do some validation and
  # a couple of checks from the list.
  str_arr.each do |str_pair|
    m = PAIR.match(str_pair.strip) or raise ArgumentError, "Bad pair: #{str_pair}"
    child, parent = m.captures

    # Enforces the extra decistion of accepting a single pair where the child
    # points to the parent (standalone root).
    return str_arr.size == 1 ? "true" : "false" if child == parent

    # Check #2 here, since we know if the child already has a parent.
    # If it's the same parent (the same pair appears twice in the input) we
    # treat it as an invalid tree.
    return "false" if parents[child]

    # Check #3 here, since we have been keeping a count of children per parent.
    return "false" if children_count[parent] == 2

    parents[child] = parent
    children_count[parent] += 1
  end

  # Check #1, a root is a node that is a parent but not a child:
  roots = parents.values.uniq - parents.keys
  return "false" if roots.size != 1
  root = roots.first

  # Check #4.
  # The child -> parent Hash can be used to walk the tree from a node through
  # its parents.
  #
  # A real path to root takes at most (nodes - 1) steps; past that we're in a
  # cycle. With one root (#1 passed) every other node is a key, so
  # nodes - 1 == parents.size.
  #
  max_steps = parents.size
  #
  # We can also assume that if we end up on a node that we already checked then
  # our own node is good, as we know that the path from here on will lead to
  # root (it already did once).
  validated = Set.new
  
  parents.keys.each do |pair|
    next if validated.include?(pair)

    met = [pair]
    current = parents[pair]
    valid = false

    i = 0
    while !valid && i < max_steps
      if validated.include?(current) || current == root
        valid = true
      else
        met << current
        current = parents[current]
        i += 1
      end
    end

    return "false" unless valid

    validated.merge(met)
  end

  return "true"
end

class TreeConstructorTest < Minitest::Test
  # --- Coderbyte-style examples ---
  def test_example_from_statement
    assert_equal "true", tree_constructor(["(1,2)", "(2,4)", "(7,2)"])
  end

  def test_example_1
    assert_equal "true", tree_constructor(["(1,2)", "(2,4)", "(5,7)", "(7,2)", "(9,5)"])
  end

  def test_example_2
    assert_equal "false", tree_constructor(["(1,2)", "(3,2)", "(2,12)", "(5,2)"])
  end

  # --- cases found while working out what "valid" means ---
  def test_empty_array_is_an_invalid_tree
    assert_equal "false", tree_constructor([])
  end

  def test_single_pair
    assert_equal "true", tree_constructor(["(1,2)"])
  end

  def test_long_chain
    assert_equal "true", tree_constructor(["(1,2)", "(2,3)", "(3,4)", "(4,5)"])
  end

  def test_node_with_two_parents
    assert_equal "false", tree_constructor(["(1,2)", "(1,3)"])
  end

  def test_duplicate_pair
    # decision: same edge listed twice is malformed input -> "false"
    assert_equal "false", tree_constructor(["(1,2)", "(1,2)"])
  end

  def test_forest_two_roots
    assert_equal "false", tree_constructor(["(1,2)", "(3,4)"])
  end

  def test_cycle_no_root
    assert_equal "false", tree_constructor(["(1,2)", "(2,1)"])
  end

  def test_self_loop_is_read_as_single_node_root_when_alone
    assert_equal "true", tree_constructor(["(1,1)"])
  end

  def test_self_loop_is_invalid_if_not_alone
    assert_equal "false", tree_constructor(["(1,1)", "(1,2)"])
  end

  def test_self_loop_is_invalid_if_not_alone_even_when_not_first
    assert_equal "false", tree_constructor(["(1,2)", "(1,1)"])
  end

  def test_detached_cycle_plus_tree
    # passes rules 1-3 (one root, <=1 parent, <=2 children) but 1,2,3
    # are unreachable from root 5
    assert_equal "false", tree_constructor(["(1,2)", "(2,3)", "(3,1)", "(4,5)"])
  end

  def test_sparse_values
    assert_equal "true", tree_constructor(["(100,7)", "(3,7)", "(42,100)"])
  end
end
