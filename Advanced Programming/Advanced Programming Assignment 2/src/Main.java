import java.util.Arrays;

/**
 * This class provides a Main class to run the exercises of the second assignment of the programming course Advanced
 * Programming (minor) at the Erasmus School of Economics.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class Main {
    public static void main(String[] args) {
        int boardSize = 5;
        int maxDepth = 6;

        // Printing out running times of questions a and b.
        System.out.println("Runtimes question B in milliseconds: " + Arrays.toString(Main.questionB(boardSize, maxDepth)));
        System.out.println("Runtimes question C in milliseconds: " + Arrays.toString(Main.questionC(boardSize, maxDepth)));

        maxDepth = 5;
        char[][] resultQuestionD = Main.questionD(boardSize,maxDepth);

        // Printing out a table with the results of the games between two computers.
        StringBuilder rowAxis = new StringBuilder("   ");
        for(int i = 0; i < resultQuestionD.length; i++) {
            rowAxis.append(i).append(" ");
        }

        System.out.println(rowAxis);
        for(int i = 0; i < resultQuestionD.length; i++) {
            StringBuilder message = new StringBuilder(i + ": ");
            for(int j = 0; j < resultQuestionD.length; j++) {
                message.append(resultQuestionD[i][j]).append(" ");
            }
            System.out.println(message);
        }

    }

    /**
     * This method runs the code to answer question B of the assignment. It performs the first move of a TicTacToe game
     * of the basic version of the MiniMax algorithm with depth up to and including the maximum depth. It returns the
     * run times in milliseconds in an array
     *
     * @param boardSize the size of the board of the game.
     * @param maxDepth the maximum depth of the MiniMax algorithm.
     * @return an array with the running times of the algorithm in milliseconds.
     */
    public static long[] questionB(int boardSize, int maxDepth) {
        long[] runningTimes = new long[maxDepth + 1];

        StopWatch timer = new StopWatch();

        for (int i = 0; i <= maxDepth; i++){
            TicTacToe ticTacToe = new TicTacToe(boardSize);
            timer.start();
            ticTacToe.doMove(MiniMax.getMove(ticTacToe, i, 'X'));
            timer.stop();
            runningTimes[i] = timer.getElapsedTime();
            timer.reset();
        }

        return runningTimes;
    }

    /**
     * This method runs the code to answer question C of the assignment. It performs the first move of a TicTacToe game
     * of the alpha-beta pruned version of the MiniMax algorithm with depth up to and including the maximum depth.
     * It returns the run times in milliseconds in an array
     *
     * @param boardSize the size of the board of the game.
     * @param maxDepth the maximum depth of the MiniMax algorithm.
     * @return an array with the running times of the algorithm in milliseconds.
     */
    public static long[] questionC(int boardSize, int maxDepth) {
        long[] runningTimes = new long[maxDepth + 1];

        StopWatch timer = new StopWatch();

        for (int i = 0; i <= maxDepth; i++){
            TicTacToe ticTacToe = new TicTacToe(boardSize);
            timer.start();
            ticTacToe.doMove(MiniMax.alphaBetaGetMove(ticTacToe, i, 'X'));
            timer.stop();
            runningTimes[i] = timer.getElapsedTime();
            timer.reset();
        }

        return runningTimes;
    }

    /**
     * This method runs the code to answer question D of the assignment. It performs TicTacToe games between two computers
     * running the MiniMax algorithm with different depths. It returns the run times in milliseconds in an array
     *
     * @param boardSize the size of the board of the game.
     * @param maxDepth the maximum depth of the MiniMax algorithm.
     * @return a double array containing the results of the games between the two computers.
     */
    public static char[][] questionD(int boardSize, int maxDepth) {
        char[][] result = new char[maxDepth + 1][maxDepth + 1];

        for (int i = 0; i <= maxDepth; i++){
            for (int j = 0; j <= maxDepth; j++) {
                TicTacToe ticTacToe = new TicTacToe(boardSize);
                result[i][j] = UserInterface.startTicTacToeMiniMaxVsMiniMax(boardSize, i, j);
            }
        }

        return result;
    }
}
