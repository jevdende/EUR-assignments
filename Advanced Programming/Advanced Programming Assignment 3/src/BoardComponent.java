import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.MouseEvent;
import java.awt.event.MouseListener;

/**
 * This class models a TicTacToe board by constructing it as a JComponent. It holds a TicTacToe game, methods to draw
 * the board, text fields containing the elapsed time since the game has started and the player name of the player whose
 * turn it is, booleans indicating if a player is an AI and the color which the board needs to be. It also holds mouse
 * listeners which track which move the player wants to do.
 *
 * @author 622894je Jesse van der Ende
 *
 */

public class BoardComponent extends JComponent {
    private static final int COMPONENT_SIZE = 550; // Pixel width and height of the component.
    private static final double PIXEL_MARGE = 0.2; // Percentage of pixels the marks need to be away from the lines of the board

    private TicTacToe ticTacToe;
    private boolean isPlayerOneAI;
    private boolean isPlayerTwoAI;

    private JTextField currentTurnPlayer;
    private JTextField currentTimePlayedTextField;
    private JTextField winningPlayer;
    private Timer timePlayedTimer;
    private int currentTimePlayed;

    private Color boardColor;
    private Color xColor;
    private Color oColor;

    /**
     * This constructor initializes the component. It sets the preferredSize, maximumSize and minimumSize to a specific
     * value and sets up the component such that the board of the TicTacToe game is drawn on it. Furthermore, it initializes
     * the color of the board to black and starts the timer of time that has elapsed since the start of the game. It also
     * initializes mouse listeners which track which move the player wants to do.
     *
     * @param ticTacToe the TicTacToe object of the game that needs to be drawn on the component.
     * @param isPlayerOneAI a boolean indicating whether the first player is an AI.
     * @param isPlayerTwoAI a boolean indicating whether the second player is an AI.
     */
    public BoardComponent(TicTacToe ticTacToe, boolean isPlayerOneAI, boolean isPlayerTwoAI) {
        super();

        // Initialize variables.
        this.setPreferredSize(new Dimension(COMPONENT_SIZE, COMPONENT_SIZE));
        this.setMaximumSize(new Dimension(COMPONENT_SIZE, COMPONENT_SIZE));
        this.setMinimumSize(new Dimension(COMPONENT_SIZE, COMPONENT_SIZE));
        this.ticTacToe = ticTacToe;
        this.isPlayerOneAI = isPlayerOneAI;
        this.isPlayerTwoAI = isPlayerTwoAI;
        this.addMouseListener(new MyMouseListener());
        this.repaint();

        this.currentTurnPlayer = new JTextField();
        updateTurnPlayerTextField();

        this.winningPlayer = new JTextField();
        updateWinningPlayer();

        this.currentTimePlayedTextField = new JTextField();
        this.currentTimePlayedTextField.setText(getTimeString(this.currentTimePlayed));

        // Construct timer which increases every second.
        TimerListener listener = new TimerListener();
        timePlayedTimer = new Timer(1000, listener);
        timePlayedTimer.start();

        // Set board colors to black.
        this.boardColor = Color.BLACK;
        this.xColor = Color.BLACK;
        this.oColor = Color.BLACK;
    }

    @Override
    public void paintComponent(Graphics g) {
        // Use the new Graphics2D object.
        Graphics2D g2 = (Graphics2D) g;
        g2.setStroke(new BasicStroke(10));

        int width = this.getWidth();
        int height = this.getHeight();
        int boardSize = ticTacToe.getBoardSize();

        // Draw board lines.
        g2.setColor(boardColor);
        for (int i = 1; i < boardSize; i++) {
            int xValue = i * (width / boardSize);
            int yValue = i * (height / boardSize);

            g2.drawLine(0, yValue, width, yValue);
            g2.drawLine(xValue, 0, xValue, height);
        }

        int pixelMarge = (int) (PIXEL_MARGE * COMPONENT_SIZE / boardSize);
        char[][] board = ticTacToe.getBoard();
        char playerOne = ticTacToe.getPlayerOne();
        char playerTwo = ticTacToe.getPlayerTwo();

        // Draw marks on the board.
        for (int i = 0; i < boardSize; i++) {
            for (int j = 0; j < boardSize; j++) {
                // Calculate coordinates of the X and O.
                int leftCornerX = i * (width / boardSize) + pixelMarge;
                int rightCornerX = (i + 1) * (width / boardSize) - pixelMarge;

                int topCornerY = j * (height / boardSize) + pixelMarge;
                int bottomCornerY = (j + 1) * (height / boardSize) - pixelMarge;

                // Draw the marks.
                if (board[i][j] == playerOne) {
                    g2.setColor(xColor);
                    g2.drawLine(leftCornerX, topCornerY, rightCornerX, bottomCornerY);
                    g2.drawLine(leftCornerX, bottomCornerY, rightCornerX, topCornerY);
                } else if (board[i][j] == playerTwo) {
                    g2.setColor(oColor);
                    g2.drawOval(leftCornerX, topCornerY, (width / boardSize) - 2 * pixelMarge, (height / boardSize) - 2 * pixelMarge);
                }
            }
        }
    }

    /**
     * This class constructs a MouseListener object that performs a move on the TicTacToe board on the tile where the
     * mouse is located.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class MyMouseListener implements MouseListener {

        @Override
        public void mouseClicked(MouseEvent e) {

        }

        @Override
        public void mousePressed(MouseEvent e) {
            if (ticTacToe.isGameFinished()) {
                launchGameIsFinished();
            } else if ((ticTacToe.getTurnPlayer() == ticTacToe.getPlayerOne() && !isPlayerOneAI) || (ticTacToe.getTurnPlayer() == ticTacToe.getPlayerTwo() && !isPlayerTwoAI)) {
                doPlayerMove(e.getX(), e.getY());
            } else {
                launchWrongPlayerTurn();
            }
        }

        @Override
        public void mouseReleased(MouseEvent e) {

        }

        @Override
        public void mouseEntered(MouseEvent e) {

        }

        @Override
        public void mouseExited(MouseEvent e) {

        }
    }

    /**
     * This class constructs a ActionListener object that increases the current time played by one every time it is called
     * and updates text in the time played text field.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class TimerListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            currentTimePlayed++;
            currentTimePlayedTextField.setText(getTimeString(currentTimePlayed));
        }
    }

    /**
     * This method performs the move of a player on the TicTacToe board. It also launches warning frames when a move is
     * not possible. It takes the x and y coordinates of the mouse on the component and transforms them into the coordinates
     * on the TicTacToe board. Furthermore, it updates the current turn player text field and launches a frame when there
     * is a new winner.
     *
     * @param x coordinates of the mouse on the component.
     * @param y coordinates of the mouse on the component.
     */
    public void doPlayerMove(int x, int y) {
        int width = this.getWidth();
        int height = this.getHeight();
        int boardSize = ticTacToe.getBoardSize();

        int resultX = boardSize * x / width;
        int resultY = boardSize * y / height;

        try {
            ticTacToe.doMove(new Coordinate(resultX, resultY));
        } catch (IllegalArgumentException e) {
            launchWrongMove();
        }
        this.repaint();

        updateTurnPlayerTextField();

        // Launch game result if game is finished.
        if (ticTacToe.isGameFinished()) {
            updateWinningPlayer();
            timePlayedTimer.stop();
            launchGameResult();
        }
    }

    /**
     * This method performs a move of an AI player on the TicTacToe board. It takes the depths of two AI players and uses
     * the depth of the AI whose turn it is to perform the MiniMax algorithm. Furthermore, it sends warnings and information
     * frames if the move can not be performed.
     *
     * @param depthAIOne depth of the first AI (value does not matter if the first player is not an AI).
     * @param depthAITwo depth of the second AI (value does not matter if the second player is not an AI).
     * @param seed the seed of the random number generator.
     */
    public void doAIMove(int depthAIOne, int depthAITwo, int seed) {
        // Check if move can be done.
        if (ticTacToe.isGameFinished()) {
            launchGameIsFinished();
            return;
        } else if (ticTacToe.getTurnPlayer() == ticTacToe.getPlayerOne() && isPlayerOneAI) {
            ticTacToe.doMove(MiniMax.alphaBetaGetMove(ticTacToe, depthAIOne, ticTacToe.getTurnPlayer(), seed));
        } else if (ticTacToe.getTurnPlayer() == ticTacToe.getPlayerTwo() && isPlayerTwoAI) {
            ticTacToe.doMove(MiniMax.alphaBetaGetMove(ticTacToe, depthAITwo, ticTacToe.getTurnPlayer(), seed));
        } else {
            launchWrongAITurn();
        }

        repaint();

        updateTurnPlayerTextField();

        // Launch game result if game is finished.
        if (ticTacToe.isGameFinished()) {
            updateWinningPlayer();
            timePlayedTimer.stop();
            launchGameResult();
        }
    }

    /**
     * This method launches a warning frame indicating that it is not the turn of the AI.
     *
     */
    public void launchWrongAITurn() {
        JOptionPane.showMessageDialog(this, "It is not the turn of the AI!", "WARNING!", JOptionPane.WARNING_MESSAGE);
    }

    /**
     * This method launches a warning frame indicating that it is not the turn of the player.
     *
     */
    public void launchWrongPlayerTurn() {
        JOptionPane.showMessageDialog(BoardComponent.this, "It is not your turn!", "WARNING!", JOptionPane.WARNING_MESSAGE);
    }

    /**
     * This method launches a warning frame indicating that the game is finished.
     *
     */
    public void launchGameIsFinished() {
        JOptionPane.showMessageDialog(BoardComponent.this, "The game is finished!", "WARNING!", JOptionPane.WARNING_MESSAGE);
    }

    /**
     * This method launches a warning frame indicating that a move is not possible.
     *
     */
    public void launchWrongMove() {
        JOptionPane.showMessageDialog(this, "This move is not possible!", "WARNING!", JOptionPane.WARNING_MESSAGE);
    }

    /**
     * This method launches a information frame presenting the result of a TicTacToe game.
     *
     */
    public void launchGameResult() {
        if (ticTacToe.getDoesGameHaveWinner()) {
            JOptionPane.showMessageDialog(BoardComponent.this, ticTacToe.getNameWinner() + " (playing with " + ticTacToe.getWinningPlayer() + ") has won the game!", "Congratulations!", JOptionPane.INFORMATION_MESSAGE);
        } else {
            JOptionPane.showMessageDialog(BoardComponent.this, "The game has ended in a draw!", "Draw!", JOptionPane.INFORMATION_MESSAGE);
        }
    }

    /**
     * This method returns a text field containing the name of the current player whose turn it is.
     *
     * @return a text field containing the name of the current player whose turn it is.
     */
    public JTextField getCurrentTurnPlayer() {
        return currentTurnPlayer;
    }

    /**
     * This method returns a text field containing the name of the winning player.
     *
     * @return a text field containing the name of the winning player.
     */
    public JTextField getWinningPlayer() {
        return winningPlayer;
    }

    /**
     * This method updates the text field containing the name of the current player whose turn it is.
     *
     */
    public void updateTurnPlayerTextField() {
        currentTurnPlayer.setText(ticTacToe.getNameTurnPlayer());
    }

    /**
     * his method updates the text field containing the state of the current game.
     *
     */
    public void updateWinningPlayer() {
        if (!ticTacToe.isGameFinished()) {
            winningPlayer.setText("There is no winner yet!");
        } else if (!ticTacToe.getDoesGameHaveWinner()) {
            winningPlayer.setText("The game has ended in a draw!");
        } else {
            winningPlayer.setText(ticTacToe.getNameWinner() + " has won the game!");
        }
    }

    /**
     * This method sets the color of the lines on the board.
     *
     * @param color the color of the lines on the board.
     */
    public void setBoardColor(Color color) {
        boardColor = new Color(color.getRGB());
    }

    /**
     * This method sets the color of the X-mark.
     *
     * @param color the color of the X-mark.
     */
    public void setXColor(Color color) {
        xColor = new Color(color.getRGB());
    }

    /**
     * This method sets the color of the O-mark.
     *
     * @param color the color of the O-mark.
     */
    public void setOColor(Color color) {
        oColor = new Color(color.getRGB());
    }

    /**
     * This method returns the text field containing the current time played.
     *
     * @return the text field containing the current time played.
     */
    public JTextField getCurrentTimePlayedTextField(){
        return currentTimePlayedTextField;
    }

    /**
     * This method resets the current time played to 0.
     *
     */
    public void resetCurrentTimePlayed() {
        currentTimePlayed = 0;
        timePlayedTimer.restart();
        currentTimePlayedTextField.setText(getTimeString(currentTimePlayed));
    }

    /**
     * This method takes a time in seconds and produces a String which nicely shows the total hours, minutes and seconds.
     *
     * @param numberOfSeconds total number of seconds which needs to be evaluated.
     * @return  a String which nicely shows the total hours, minutes and seconds.
     */
    public static String getTimeString(int numberOfSeconds) {
        StringBuilder timeString = new StringBuilder("");
        int secondsInMinute = 60;
        int minutesInHour = 60;
        int secondsInHour = secondsInMinute * minutesInHour;

        // Is the time longer than a minute?
        if (numberOfSeconds < secondsInMinute) {
            timeString.append(numberOfSeconds).append(" second");
            if (numberOfSeconds != 1) {
                timeString.append("s");
            }
            // Is the time longer than an hour?
        } else if (numberOfSeconds < secondsInHour) {
            int minutes = numberOfSeconds / secondsInMinute;
            int seconds = numberOfSeconds - minutes * secondsInMinute;

            timeString.append(minutes).append(" minute");
            if (minutes != 1) {
                timeString.append("s");
            }
            timeString.append(" and ").append(seconds).append(" second");
            if (seconds != 1) {
                timeString.append("s");
            }

        } else {
            int hours = numberOfSeconds / secondsInHour;
            int minutes = (numberOfSeconds - hours * secondsInHour) / secondsInMinute;
            int seconds = numberOfSeconds - hours * secondsInHour - minutes * secondsInMinute;

            timeString.append(hours).append(" hour");
            if (hours != 1) {
                timeString.append("s");
            }
            timeString.append(", ");

            timeString.append(minutes).append(" minute");
            if (minutes != 1) {
                timeString.append("s");
            }
            timeString.append(" and ").append(seconds).append(" second");
            if (seconds != 1) {
                timeString.append("s");
            }
        }
        timeString.append(".");

        return timeString.toString();
    }
}