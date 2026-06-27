# Tests for the tic-tac-toe game. Run with: ruby tic_tac_toe_test.rb
require "minitest/autorun"
require "stringio"
require_relative "tic_tac_toe"

class BoardTest < Minitest::Test
  def setup
    @board = Board.new
  end

  def test_place_marks_a_free_cell_and_returns_true
    assert @board.place(1, "X")
  end

  def test_place_rejects_an_occupied_cell
    @board.place(1, "X")
    refute @board.place(1, "O")
  end

  def test_place_rejects_positions_out_of_range
    refute @board.place(0, "X")
    refute @board.place(10, "X")
  end

  def test_place_rejects_the_lower_boundary_without_wrapping
    # position 0 -> index -1 must not mark the last cell
    refute @board.place(0, "X")
    assert @board.place(9, "O"), "last cell should still be free"
  end

  def test_no_winner_on_an_empty_board
    assert_nil @board.winner
  end

  def test_winner_detects_a_row
    [1, 2, 3].each { |pos| @board.place(pos, "X") }
    assert_equal "X", @board.winner
  end

  def test_winner_detects_a_column
    [1, 4, 7].each { |pos| @board.place(pos, "O") }
    assert_equal "O", @board.winner
  end

  def test_winner_detects_a_diagonal
    [1, 5, 9].each { |pos| @board.place(pos, "X") }
    assert_equal "X", @board.winner
  end

  def test_winner_detects_the_anti_diagonal
    [3, 5, 7].each { |pos| @board.place(pos, "O") }
    assert_equal "O", @board.winner
  end

  def test_no_winner_for_a_mixed_line
    @board.place(1, "X")
    @board.place(2, "O")
    @board.place(3, "X")
    assert_nil @board.winner
  end

  def test_full_is_false_on_a_fresh_board
    refute @board.full?
  end

  def test_full_is_true_when_every_cell_is_taken
    (1..9).each { |pos| @board.place(pos, "X") }
    assert @board.full?
  end

  def test_display_renders_a_3x3_grid
    out = capture_io { @board.display }.first
    assert_match("1 | 2 | 3", out)
    assert_match("---+---+---", out)
  end
end

class PlayerTest < Minitest::Test
  def test_exposes_name_and_marker
    player = Player.new("Ann", "X")
    assert_equal "Ann", player.name
    assert_equal "X", player.marker
  end
end

class GameTest < Minitest::Test
  # Runs a full game by feeding scripted input through stdin and capturing output.
  def run_game(input)
    output = +""
    $stdin = StringIO.new(input)
    $stdout = StringIO.new(output)
    Game.new.play
    output
  ensure
    $stdin = STDIN
    $stdout = STDOUT
  end

  def test_x_wins_with_a_top_row
    # names, then X:1 O:4 X:2 O:5 X:3
    out = run_game("Ann\nBob\n1\n4\n2\n5\n3\n")
    assert_match("Ann (X) wins!", out)
  end

  def test_a_filled_board_with_no_line_is_a_draw
    # X:1 O:2 X:3 O:5 X:4 O:6 X:8 O:7 X:9
    out = run_game("\n\n1\n2\n3\n5\n4\n6\n8\n7\n9\n")
    assert_match("It's a draw!", out)
  end

  def test_empty_name_falls_back_to_a_default
    out = run_game("\n\n1\n4\n2\n5\n3\n")
    assert_match("Player 1 (X) wins!", out)
  end

  def test_invalid_move_is_reprompted
    # Player 1 first tries an out-of-range cell, then a valid one.
    out = run_game("Ann\nBob\n0\n1\n4\n2\n5\n3\n")
    assert_match("Invalid move. Try again.", out)
    assert_match("Ann (X) wins!", out)
  end
end
