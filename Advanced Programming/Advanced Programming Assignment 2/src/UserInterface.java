/**
 * This class provides a method to simulate TicTacToe games between computers and an interface to see how a game has ended.
 *
 * @author 622894je Jesse van der Ende
 */
public class UserInterface {
    /**
     * This method simulates a TicTacToe game between two computers using the MiniMax algorithm with specified depths.
     * It prints the information about the game and the board of the finished game. Furthermore, it returns the player
     * who won and if the game has ended in a draw, it returns the character of the 'unmarked' character of the board.
     *
     * @param boardSize the size of the board of the TicTacToe game.
     * @param depthOne the depth of the algorithm the computer uses who plays with 'X'.
     * @param depthTwo the depth of the algorithm the computer uses who plays with 'O'.
     * @return the character of the winning computer, if game ended in a draw it returns the 'unmarked sign' of the board.
     */
    public static char startTicTacToeMiniMaxVsMiniMax(int boardSize, int depthOne, int depthTwo) {
        TicTacToe ticTacToe = new TicTacToe(boardSize);
        System.out.println("Computer One with depth " + depthOne + " against computer Two with depth " + depthTwo + ". Computer One plays with 'X', computer Two plays with 'O'. Computer One starts.");

        int depth = 0;

        while (!ticTacToe.isGameFinished()) {
            if (ticTacToe.getTurnPlayer() == 'X') {
                depth = depthOne;
            } else {
                depth = depthTwo;
            }
            ticTacToe.doMove(MiniMax.alphaBetaGetMove(ticTacToe, depth, ticTacToe.getTurnPlayer()));
        }

        UserInterface.printBoard(ticTacToe);

        if (ticTacToe.getDoesGameHaveWinner()) {
            return ticTacToe.getWinningPlayer();
        } else {
            return ticTacToe.getUnMarked();
        }
    }

    /**
     * This method prints the board of a TicTacToe object such that the user can see the state of the game.
     *
     * @param ticTacToe the TicTacToe object of which the board needs to be printed.
     */
    public static void printBoard(TicTacToe ticTacToe) {
        char[][] board = ticTacToe.getBoard();
        int boardSize = ticTacToe.getBoardSize();

        StringBuilder columnNumbers = new StringBuilder("  ");
        for (int i = 0; i < boardSize; i++) {
            columnNumbers.append(" ").append(i);
        }
        System.out.println(columnNumbers);
        
        
        for (int i = 0; i < boardSize; i++) {
            StringBuilder message = new StringBuilder(i + " |");
            for (int j = 0; j < boardSize; j++) {
                message.append(board[i][j]).append("|");
            }
            System.out.println(message);
        }
        
    }
}
