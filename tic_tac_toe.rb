# Command-line tic-tac-toe for two players.

# 3x3 game board. Knows only about its own cells:
# renders itself, places a marker and checks for a win/draw.
class Board
  WINNING_LINES = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], # rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], # columns
    [0, 4, 8], [2, 4, 6]             # diagonals
  ].freeze

  def initialize
    @cells = Array.new(9) { |i| (i + 1).to_s }
  end

  def display
    rows = @cells.each_slice(3).map { |row| " #{row.join(' | ')} " }
    puts
    puts rows.join("\n---+---+---\n")
    puts
  end

  # Places a marker if the cell is free. Returns true on success.
  def place(position, marker)
    index = position - 1
    return false unless valid_move?(index)

    @cells[index] = marker
    true
  end

  def winner
    WINNING_LINES.each do |line|
      a, b, c = line.map { |i| @cells[i] }
      return a if a == b && b == c
    end
    nil
  end

  def full?
    @cells.none? { |cell| cell =~ /\A\d\z/ }
  end

  private

  def valid_move?(index)
    index.between?(0, 8) && @cells[index] =~ /\A\d\z/
  end
end

# A player only holds a name and its marker.
class Player
  attr_reader :name, :marker

  def initialize(name, marker)
    @name = name
    @marker = marker
  end
end

# Drives the game flow: alternates players, asks for moves, announces the result.
class Game
  def initialize
    @board = Board.new
    @players = [
      create_player(1, 'X'),
      create_player(2, 'O')
    ]
    @current = 0
  end

  def play
    loop do
      @board.display
      take_turn(current_player)

      if (mark = @board.winner)
        finish(winner_message(mark))
        break
      elsif @board.full?
        finish("It's a draw!")
        break
      end

      switch_player
    end
  end

  private

  def create_player(number, marker)
    print "Player #{number} name (marker #{marker}): "
    name = gets.chomp
    name = "Player #{number}" if name.empty?
    Player.new(name, marker)
  end

  def current_player
    @players[@current]
  end

  def switch_player
    @current = 1 - @current
  end

  def take_turn(player)
    loop do
      print "#{player.name} (#{player.marker}), choose a cell (1-9): "
      position = gets.chomp.to_i
      break if @board.place(position, player.marker)

      puts "Invalid move. Try again."
    end
  end

  def winner_message(mark)
    winner = @players.find { |p| p.marker == mark }
    "#{winner.name} (#{winner.marker}) wins!"
  end

  def finish(message)
    @board.display
    puts message
  end
end

Game.new.play if __FILE__ == $PROGRAM_NAME
