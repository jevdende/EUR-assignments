//package Github;
//import java.util.Scanner;
//
//public class UserInterface {
//    public static  void startTicTacToePlayerVsPlayer(int boardSize) {
//        TicTacToe ticTacToe = new TicTacToe(boardSize);
//        System.out.println("Player one plays with X, player two plays with O.");
//
//        Scanner scanner = new Scanner(System.in);
//
//        while (!ticTacToe.isGameFinished()) {
//            UserInterface.printBoard(ticTacToe);
//
//            System.out.println("Player playing with "+ ticTacToe.getTurnPlayer() + ", give row-number for next move: ");
//            int xCoordinate = scanner.nextInt();
//
//            System.out.println("Player playing with "+ ticTacToe.getTurnPlayer() + ", give column-number for next move: ");
//            int yCoordinate = scanner.nextInt();
//
//            try {
//                ticTacToe.doMove(new Coordinate(xCoordinate, yCoordinate));
//            } catch (IllegalArgumentException e) {
//                System.out.println(e.getMessage());
//                System.out.println("Try again:");
//            }
//        }
//
//        UserInterface.printBoard(ticTacToe);
//
//        if (ticTacToe.getDoesGameHaveWinner()) {
//            System.out.println("The winning player is the player playing with " + ticTacToe.getWinningPlayer() + ".");
//        } else {
//            System.out.println("The game has ended in a draw.");
//        }
//    }
//
//    public static void startTicTacToePlayerVsMiniMax(int boardSize, int depth) {
//        TicTacToe ticTacToe = new TicTacToe(boardSize);
//        System.out.println("Computer plays with X, player plays with O. Computer starts.");
//
//        Scanner scanner = new Scanner(System.in);
//
//
//        ticTacToe.doMove(MiniMax.getMove(ticTacToe, depth, 'X'));
//
//        while (!ticTacToe.isGameFinished()) {
//            UserInterface.printBoard(ticTacToe);
//
//            System.out.println("Player playing with "+ ticTacToe.getTurnPlayer() + ", give row-number for next move: ");
//            int xCoordinate = scanner.nextInt();
//
//            System.out.println("Player playing with "+ ticTacToe.getTurnPlayer() + ", give column-number for next move: ");
//            int yCoordinate = scanner.nextInt();
//
//            try {
//                ticTacToe.doMove(new Coordinate(xCoordinate, yCoordinate));
//            } catch (IllegalArgumentException e) {
//                System.out.println(e.getMessage());
//                System.out.println("Try again:");
//                continue;
//            }
//
//            if (ticTacToe.isGameFinished()) {
//                continue;
//            }
//
//            ticTacToe.doMove(MiniMax.getMove(ticTacToe, depth, 'X'));
//        }
//
//        UserInterface.printBoard(ticTacToe);
//
//        if (ticTacToe.getDoesGameHaveWinner() && ticTacToe.getWinningPlayer() == 'X') {
//            System.out.println("The computer won!");
//        } else if (ticTacToe.getDoesGameHaveWinner() && ticTacToe.getWinningPlayer() == 'O') {
//            System.out.println("The player won!");
//        } else {
//            System.out.println("The game has ended in a draw.");
//        }
//    }
//
//    public static char startTicTacToeMiniMaxVsMiniMax(int boardSize, int depthOne, int depthTwo) {
//        TicTacToe ticTacToe = new TicTacToe(boardSize);
//        System.out.println("Computer One with depth " + depthOne + " against computer Two with depth " + depthTwo + ". Computer One plays with 'X', computer Two plays with 'O'. Computer One starts.");
//
//        int depth = 0;
//
//        while (!ticTacToe.isGameFinished()) {
//
//            if (ticTacToe.getTurnPlayer() == 'X') {
//                depth = depthOne;
//            } else {
//                depth = depthTwo;
//            }
//
//            ticTacToe.doMove(MiniMax.alphaBetaGetMove(ticTacToe, depth, ticTacToe.getTurnPlayer()));
//        }
//
//        UserInterface.printBoard(ticTacToe);
//
//        if (ticTacToe.getDoesGameHaveWinner()) {
//            System.out.println("The computer playing with " + ticTacToe.getWinningPlayer() + " won!");
//            return ticTacToe.getWinningPlayer();
//        } else {
//            System.out.println("The game has ended in a draw.");
//            return ticTacToe.getUnMarked();
//        }
//    }
//
//    public static void printBoard(TicTacToe ticTacToe) {
//        char[][] board = ticTacToe.getBoard();
//        int boardSize = ticTacToe.getBoardSize();
//
//        StringBuilder columnNumbers = new StringBuilder("  ");
//        for (int i = 0; i < boardSize; i++) {
//            columnNumbers.append(" ").append(i);
//        }
//        System.out.println(columnNumbers);
//
//
//        for (int i = 0; i < boardSize; i++) {
//            StringBuilder message = new StringBuilder(i + " |");
//            for (int j = 0; j < boardSize; j++) {
//                message.append(board[i][j]).append("|");
//            }
//            System.out.println(message);
//        }
//
//    }
//}
