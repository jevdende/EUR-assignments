import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/**
 * This class provides methods to determine the best move in a TicTacToe game according to the MiniMax algorithm.
 * It provides the basic version of the algorithm, as well as the alpha-beta pruned version of the algorithm.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class MiniMax {

    /**
     * This method performs the basic version of the MiniMax algorithm to give values to a certain state of the
     * TicTacToe game. It alternates between playing as the two players in the game and determines each turn what the
     * player should do. It returns the highest value of the board for the player it plays as when the algorithm is in a
     * leaf node of the MiniMax tree.
     *
     * @param ticTacToe the game which the algorithm needs to value.
     * @param depth the depth at which the algorithm needs to search.
     * @param maximizingPlayer indicates if the method is now at the turn of the maximizing or minimizing player.
     * @param playingAsPlayer the character for which the algorithm needs to value the board.
     * @return the value of the board in the TicTacToe game.
     */
    public static int miniMax(TicTacToe ticTacToe, int depth, boolean maximizingPlayer, char playingAsPlayer) {
        // If game is finished or depth is zero, return the value of the corresponding board.
        if (depth == 0 || ticTacToe.isGameFinished()) {
            if (ticTacToe.getDoesGameHaveWinner() && ticTacToe.getWinningPlayer() == playingAsPlayer) {
                return 1;
            } else if (ticTacToe.getDoesGameHaveWinner()){
                return -1;
            } else {
                return 0;
            }
        }


        int boardValue = 0;
        List<Coordinate> listOfPossibleMoves = new ArrayList<>(ticTacToe.getListOfPossibleMoves());

        // Find the maximum value of a board for the maximising player
        if (maximizingPlayer) {
            boardValue = Integer.MIN_VALUE;
            for (Coordinate possibleMove : listOfPossibleMoves) {
                ticTacToe.doMove(possibleMove);
                boardValue = Math.max(boardValue, miniMax(ticTacToe, depth - 1, false, playingAsPlayer));
                ticTacToe.undoMove(possibleMove);
            }
            // Find the minimum value of a board for the minimising player
        } else {
            boardValue = Integer.MAX_VALUE;
            for (Coordinate possibleMove : listOfPossibleMoves) {
                ticTacToe.doMove(possibleMove);
                boardValue = Math.min(boardValue, miniMax(ticTacToe, depth - 1, true, playingAsPlayer));
                ticTacToe.undoMove(possibleMove);
            }
        }

        return boardValue;
    }

    /**
     * This method determines the best move of a player in a TicTacToe game by performing the basic version of MiniMax algorithm. It returns
     * the coordinates of the best move in an array. If two moves are valued as equally good, the method picks one of them at random.
     *
     * @param ticTacToe the game in which the method needs to determine the best move.
     * @param depth the maximum depth at which the algorithm needs to search.
     * @param playingAsPlayer the character of the player whose best move needs to be determined.
     * @param seed the seed of the random number generator.
     * @return the coordinates of the best moves of the player.
     */
    public static Coordinate getMove(TicTacToe ticTacToe, int depth, char playingAsPlayer, int seed) {
        if (depth < 0) {
            throw new IllegalArgumentException("Depth can not be negative");
        }

        List<Coordinate> possibleMoves = new ArrayList<>(ticTacToe.getListOfPossibleMoves());
        Random randomNumberGenerator = new Random(seed);

        // Pick move from all the possible moves randomly if depth is 0.
        if (depth == 0) {
            int moveIndex = randomNumberGenerator.nextInt(possibleMoves.size());

            return possibleMoves.get(moveIndex);
        }

        List<Coordinate> bestMoves = new ArrayList<>();
        int highestValue = Integer.MIN_VALUE;

        for (Coordinate move : possibleMoves) {
            // Do the move and check the value of the board by using MiniMax.
            ticTacToe.doMove(move);
            int currentBoardValue = MiniMax.miniMax(ticTacToe, depth - 1, false, playingAsPlayer);
            ticTacToe.undoMove(move);

            // Select the move with the highest value.
            if (currentBoardValue > highestValue) {
                bestMoves = new ArrayList<>();
                bestMoves.add(move);
                highestValue = currentBoardValue;

                // If multiple moves with same value, add them to a list.
            } else if (currentBoardValue == highestValue) {
                bestMoves.add(move);
            }
        }

        // Of all the moves with the highest same value, pick one randomly
        int moveIndex = randomNumberGenerator.nextInt(bestMoves.size());

        return bestMoves.get(moveIndex);
    }

    /**
     * This method performs the alpha-beta pruned version of the MiniMax algorithm to give values to a certain state of the
     * TicTacToe game. It alternates between playing as the two players in the game and determines each turn what the
     * player should do. It also uses two variables alpha and beta to hold the best value for the maximising player and
     * minimizing player and cuts of nodes if they will never be reached in the actual game. It returns the highest value
     * of the board for the player it plays as when the algorithm is in a leaf node of the MiniMax tree.
     *
     * @param ticTacToe the game which the algorithm needs to value.
     * @param depth the depth at which the algorithm needs to search.
     * @param maximizingPlayer indicates if the method is now at the turn of the maximizing or minimizing player.
     * @param playingAsPlayer the character for which the algorithm needs to value the board.
     * @param alpha the minimum score the maximizing player is assured of.
     * @param beta the maximum score the minimizing player is assured of
     * @return the value of the board in the TicTacToe game.
     */
    public static int alphaBetaMiniMax(TicTacToe ticTacToe, int depth, boolean maximizingPlayer, char playingAsPlayer, int alpha, int beta) {
        // If game is finished or depth is zero, return the value of the corresponding board.
        if (depth == 0 || ticTacToe.isGameFinished()) {
            if (ticTacToe.getDoesGameHaveWinner() && ticTacToe.getWinningPlayer() == playingAsPlayer) {
                return 1;
            } else if (ticTacToe.getDoesGameHaveWinner()){
                return -1;
            } else {
                return 0;
            }
        }


        int boardValue = 0;
        List<Coordinate> listOfPossibleMoves = new ArrayList<>(ticTacToe.getListOfPossibleMoves());

        // Find the maximum value of a board for the maximising player
        if (maximizingPlayer) {
            boardValue = Integer.MIN_VALUE;
            for (Coordinate possibleMove : listOfPossibleMoves) {
                ticTacToe.doMove(possibleMove);
                boardValue = Math.max(boardValue, alphaBetaMiniMax(ticTacToe, depth - 1, false, playingAsPlayer, alpha, beta));
                ticTacToe.undoMove(possibleMove);

                // Stop searching if node will not be reached in the actual game.
                alpha = Math.max(alpha, boardValue);
                if (boardValue >= beta) {
                    break;
                }
            }
            // Find the minimum value of a board for the minimising player
        } else {
            boardValue = Integer.MAX_VALUE;
            for (Coordinate possibleMove : listOfPossibleMoves) {
                ticTacToe.doMove(possibleMove);
                boardValue = Math.min(boardValue, alphaBetaMiniMax(ticTacToe, depth - 1, true, playingAsPlayer, alpha, beta));
                ticTacToe.undoMove(possibleMove);

                // Stop searching if node will not be reached in the actual game.
                beta = Math.min(beta, boardValue);
                if (boardValue <= alpha) {
                    break;
                }
            }
        }

        return boardValue;
    }

    /**
     * This method determines the best move of a player in a TicTacToe game by performing the alpha-beta pruned version
     * of MiniMax algorithm. It returns the coordinates of the best move in an array. If two moves are valued as equally
     * good, the method picks one of them at random.
     *
     * @param ticTacToe the game in which the method needs to determine the best move.
     * @param depth the maximum depth at which the algorithm needs to search.
     * @param playingAsPlayer the character of the player whose best move needs to be determined.
     * @param seed the seed of the random number generator.
     * @return the coordinates of the best moves of the player.
     */
    public static Coordinate alphaBetaGetMove(TicTacToe ticTacToe, int depth, char playingAsPlayer, int seed) {
        if (depth < 0) {
            throw new IllegalArgumentException("Depth can not be negative");
        }

        List<Coordinate> possibleMoves = new ArrayList<>(ticTacToe.getListOfPossibleMoves());
        Random randomNumberGenerator = new Random(seed);

        // Pick move from all the possible moves randomly if depth is 0.
        if (depth == 0) {
            int moveIndex = randomNumberGenerator.nextInt(possibleMoves.size());

            return possibleMoves.get(moveIndex);
        }

        List<Coordinate> bestMoves = new ArrayList<>();
        int highestValue = Integer.MIN_VALUE;

        for (Coordinate move : possibleMoves) {
            // Do the move and check the value of the board by using MiniMax.
            ticTacToe.doMove(move);
            int currentBoardValue = MiniMax.alphaBetaMiniMax(ticTacToe, depth - 1, false, playingAsPlayer, Integer.MIN_VALUE, Integer.MAX_VALUE);
            ticTacToe.undoMove(move);

            // Select the move with the highest value.
            if (currentBoardValue > highestValue) {
                bestMoves = new ArrayList<>();
                bestMoves.add(move);
                highestValue = currentBoardValue;

                // If multiple moves with same value, add them to a list.
            } else if (currentBoardValue == highestValue) {
                bestMoves.add(move);
            }
        }

        // Of all the moves with the highest same value, pick one randomly
        int moveIndex = randomNumberGenerator.nextInt(bestMoves.size());

        return bestMoves.get(moveIndex);
    }
}
