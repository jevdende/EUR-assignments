package Github;

import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        StopWatch timer = new StopWatch();

        timer.start();
        System.out.println(Arrays.toString(MiniMax.getBestMove(new Board())));
        timer.stop();

        System.out.println("Elapsed time in milliseconds: " + timer.getElapsedTime());

        timer.reset();
        timer.start();
        System.out.println(Arrays.toString(MiniMaxAlphaBeta.getBestMove(new Board())));
        timer.stop();

        System.out.println("Elapsed time in milliseconds: " + timer.getElapsedTime());
    }
}
