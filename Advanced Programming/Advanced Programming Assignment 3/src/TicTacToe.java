import java.util.ArrayList;
import java.util.List;

/**
 * This class models a framework of a Tic-Tac-Toe game. It stores the player, the board, the list of possible moves, a boolean
 * if the game is finished and a boolean if there is a winner. Furthermore, it provides methods to make new moves on the
 * board and to check the state of the game.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class TicTacToe {
    private final int boardSize;
    private final char[][] board;
    private final char playerOne;
    private final char playerTwo;
    private final char unMarked;
    private boolean isGameFinished;
    private boolean doesGameHaveWinner;
    private char turnPlayer;
    private char winningPlayer;
    private int numberOfMoves;
    private List<Coordinate> listOfPossibleMoves;
    private String playerOneName;
    private String playerTwoName;

    /**
     * This constructor store that size of the board of the Tic-Tac-Toe game and initializes all the other variables.
     * It constructs two players 'X' and 'O' and gives player 'X' the first turn. Furthermore, it adds all coordinates
     * to the list of possible moves and initializes the names of the players.
     *
     * @param boardSize the size of the board of the Tic-Tac-Toe game.
     * @param playerOneName the name of the first player.
     * @param playerTwoName the name of the second player.
     */
    public TicTacToe(int boardSize, String playerOneName, String playerTwoName){
        this.boardSize = boardSize;
        this.board = new char[boardSize][boardSize];
        this.playerOne = 'X';
        this.playerTwo = 'O';
        this.unMarked = '-';
        this.isGameFinished = false;
        this.doesGameHaveWinner = false;
        this.turnPlayer = this.playerOne;
        this.numberOfMoves = 0;
        this.listOfPossibleMoves = new ArrayList<>();
        this.constructBoard();
        this.playerOneName = playerOneName;
        this.playerTwoName = playerTwoName;
    }

    /**
     * This method provides a way to store a new move on the board of the Tic-Tac-Toe game. It takes as an argument
     * the Coordinate object corresponding with the new moves position on the board. After performing the move, it checks
     * if the game has ended and switches turns.
     *
     * @param coordinate the coordinate of the new move.
     * @throws IllegalArgumentException if the given coordinate is not in the list of possible moves or if the game
     * is already finished.
     */
    public void doMove(Coordinate coordinate) {
        if (!listOfPossibleMoves.contains(coordinate)) {
            throw new IllegalArgumentException("Given coordinates are not correct.");
        }

        if (isGameFinished) {
            throw new IllegalArgumentException("Game is over, can not do a new move.");
        }

        listOfPossibleMoves.remove(coordinate);
        board[coordinate.getXCoordinate()][coordinate.getYCoordinate()] = turnPlayer;
        numberOfMoves++;

        // Check if the game has ended
        this.checkGameState(coordinate);

        // Switch turns.
        this.switchTurns();
    }

    /**
     * This method provides a way to undo a move on the board of the Tic-Tac-Toe game. It takes as an argument
     * the Coordinate object corresponding with the move position on the board. After undoing the move, it checks the
     * whole board if the game has ended and switches the turns back.
     *
     * @param coordinate the coordinate of the move which needs to be undone.
     * @throws IllegalArgumentException if the given coordinate is in the list of possible moves or if it outreaches the boards size.
     */
    public void undoMove(Coordinate coordinate) {
        if (listOfPossibleMoves.contains(coordinate) || coordinate.getXCoordinate() > boardSize || coordinate.getYCoordinate() > boardSize){
            throw new IllegalArgumentException("Given coordinates are not correct.");
        }


        listOfPossibleMoves.add(coordinate);
        board[coordinate.getXCoordinate()][coordinate.getYCoordinate()] = unMarked;
        numberOfMoves--;

        // Check if there is a winner, even though we undid the move.
        this.checkGameState();

        // Switch turns back to undo the move.
        this.switchTurns();
    }

    /**
     * This method checks the state of the game. It checks the whole board for a row, column or diagonal for which a player
     * has marked all the elements. Furthermore, it checks if the game resulted in a draw. After checking the state of
     * the game, it updates the variables.
     */
    private void checkGameState(){
        for (int i = 0; i < boardSize; i++) {
            char[] boardRow = board[i];
            char[] boardColumn = this.getBoardColumn(i);

            if (TicTacToe.allEqual(boardRow, playerOne) || TicTacToe.allEqual(boardColumn,playerOne)) {
                isGameFinished = true;
                doesGameHaveWinner = true;
                winningPlayer = playerOne;
            }

            if (TicTacToe.allEqual(boardRow, playerTwo) || TicTacToe.allEqual(boardColumn,playerTwo)) {
                isGameFinished = true;
                doesGameHaveWinner = true;
                winningPlayer = playerTwo;
            }
        }

        char[] boardDiagonal = new char[boardSize];
        char[] boardDiagonal2 = new char[boardSize];

        for (int i = 0; i < boardSize; i++) {
            boardDiagonal[i] = board[i][i];
        }

        int j = boardSize - 1;
        for (int i = 0; i < boardSize; i++) {
            boardDiagonal2[i] = board[i][j];
            j--;
        }

        if (TicTacToe.allEqual(boardDiagonal2, playerOne) || TicTacToe.allEqual(boardDiagonal, playerOne)) {
            isGameFinished = true;
            doesGameHaveWinner = true;
            winningPlayer = playerOne;
        } else if (TicTacToe.allEqual(boardDiagonal2, playerTwo) || TicTacToe.allEqual(boardDiagonal, playerTwo)) {
            isGameFinished = true;
            doesGameHaveWinner = true;
            winningPlayer = playerTwo;
        } else if (numberOfMoves == boardSize * boardSize) {
            isGameFinished = true;
        } else {
            isGameFinished = false;
            doesGameHaveWinner = false;
        }
    }

    /**
     * This method checks the state of the game. It looks at the row and column of a certain coordinate to determine if
     * there is a winner. Furthermore, it checks the diagonal if necessary and checks if the game resulted in a draw.
     * After checking the state of the game, it updates the variables.
     */
    private void checkGameState(Coordinate coordinate) {
        int row = coordinate.getXCoordinate();
        int column = coordinate.getYCoordinate();

        char[] boardRow = board[row];
        char[] boardColumn = this.getBoardColumn(column);
        char[] boardDiagonal = new char[boardSize];
        char[] boardDiagonal2 = new char[boardSize];

        // Only check diagonals if the new move is on the diagonal.
        if (row == column) {
            for (int i = 0; i < boardSize; i++) {
                boardDiagonal[i] = board[i][i];
            }
        }

        if (row + column == boardSize - 1) {
            int j = boardSize - 1;
            for (int i = 0; i < boardSize; i++) {
                boardDiagonal2[i] = board[i][j];
                j--;
            }
        }

        if (TicTacToe.allEqual(boardRow, turnPlayer) || TicTacToe.allEqual(boardColumn, turnPlayer) || (TicTacToe.allEqual(boardDiagonal, turnPlayer) && row == column) || (TicTacToe.allEqual(boardDiagonal2, turnPlayer) && row + column == boardSize - 1)) {
            isGameFinished = true;
            doesGameHaveWinner = true;
            winningPlayer = turnPlayer;
        } else if (numberOfMoves == boardSize * boardSize) {
            isGameFinished = true;
        }
    }

    /**
     * This method switches the turn to the other player.
     */
    private void switchTurns() {
        if (turnPlayer == playerOne) {
            turnPlayer = playerTwo;
        } else {
            turnPlayer = playerOne;
        }
    }

    /**
     * This method returns the specified column of the board.
     *
     * @param column the index of the column which needs to be returned.
     * @return the column which needs to be returned.
     */
    public char[] getBoardColumn(int column) {
        char[] boardColumn = new char[boardSize];

        for (int i = 0; i < boardSize ; i++) {
            boardColumn[i] = board[i][column];
        }

        return boardColumn;
    }

    /**
     * This method returns the current board of the game.
     *
     * @return the current board of the game.
     */
    public char[][] getBoard() {
        return board;
    }

    /**
     * This method returns the character of the player whose turn it currently is.
     *
     * @return the character of the player whose turn it currently is.
     */
    public char getTurnPlayer() {
        return turnPlayer;
    }

    /**
     * This method returns the character of the player who won. If there is no winner yet, it will throw an
     * UnsupportedOperationException.
     *
     * @return the character of the winning player.
     * @throws UnsupportedOperationException if there is no winner yet.
     */
    public char getWinningPlayer() {
        if (!doesGameHaveWinner) {
            throw new UnsupportedOperationException("There is no winner yet!");
        }
         return this.winningPlayer;
    }

    /**
     * This method returns the character of the game which indicated that a spot on the board has not yet been marked.
     *
     * @return the character of the game which indicated that a spot on the board has not yet been marked.
     */
    public char getUnMarked() {
        return unMarked;
    }

    /**
     * This method returns the list of coordinates at which it is still possible to do a move in the game.
     *
     * @return the list of coordinates at which it is still possible to do a move in the game.
     */
    public List<Coordinate> getListOfPossibleMoves() {
        return listOfPossibleMoves;
    }

    /**
     * This method returns a boolean which indicates if the game has a winner.
     *
     * @return true if the game has a winner and false otherwise.
     */
    public boolean getDoesGameHaveWinner() {
        return doesGameHaveWinner;
    }

    /**
     * This method returns a boolean which indicates if the game is finished.
     *
     * @return true if the game is finished and false otherwise.
     */
    public boolean isGameFinished() {
        return isGameFinished;
    }

    /**
     * This method returns the size of the board.
     *
     * @return the size of the board.
     */
    public int getBoardSize() {
        return boardSize;
    }

    /**
     * This method determines if an array contains elements which are all equal to a specified other element.
     * Returns true if this is the case and false otherwise.
     *
     * @param array the array which needs to be checked.
     * @param player the character of which the elements in the array need to be equal to.
     * @return true if all elements in the array are equal to the specified other element and false otherwise.
     */
    public static boolean allEqual(char[] array, char player) {
        for (char element : array) {
            if (element != player) {
                return false;
            }
        }

        return true;
    }

    /**
     * This method gets the character of player one.
     *
     * @return the character of payer one.
     */
    public char getPlayerOne() {
        return playerOne;
    }

    /**
     * This method gets the character of player two.
     *
     * @return the character of payer two.
     */
    public char getPlayerTwo() {
        return playerTwo;
    }

    /**
     * This method resets the TicTacToe game. It resets the board to a board with no moves done and updates the list of
     * possible moves. Furthermore, it sets all the variables back to the value of when the game was initialized.
     *
     */
    public void reset() {
        isGameFinished = false;
        doesGameHaveWinner = false;
        turnPlayer = playerOne;
        numberOfMoves = 0;
        listOfPossibleMoves = new ArrayList<>();
        constructBoard();
    }

    /**
     * This method constructs the board and list of possible moves. It sets all the characters on the board equal to the
     * unmarked character, and adds all coordinates to the list of possible moves.
     *
     */
    public void constructBoard() {
        for (int i = 0; i < boardSize; i++) {
            for (int j = 0; j < boardSize; j++){
                board[i][j] = this.unMarked;

                this.listOfPossibleMoves.add(new Coordinate(i,j));
            }
        }
    }

    /**
     * This method gets the name of the player who won.
     *
     * @return the name of the player who won.
     */
    public String getNameWinner() {
        if (getWinningPlayer() == playerOne) {
            return playerOneName;
        }  else {
            return playerTwoName;
        }
    }

    /**
     * This method gets the name of the player whose turn it is.
     *
     * @return the name of the player whose turn it is.
     */
    public String getNameTurnPlayer() {
        if (getTurnPlayer() == playerOne) {
            return playerOneName;
        }  else {
            return playerTwoName;
        }
    }

    /**
     * This method gets the name of the first player.
     *
     * @return the name of the first player.
     */
    public String getPlayerOneName() {
        return playerOneName;
    }

    /**
     * This method gets the name of the second player.
     *
     * @return the name of the second player.
     */
    public String getPlayerTwoName() {
        return playerTwoName;
    }
}
