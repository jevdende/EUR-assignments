import javax.swing.*;
import javax.swing.border.BevelBorder;
import javax.swing.border.Border;
import javax.swing.border.TitledBorder;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

/**
 * This class creates a frame to display a TicTacToe game with settings and a BoardComponent. It displays the BoardComponent,
 * the current game state showing the players and winners etc. and the settings of the AI with some buttons. The user can
 * specify in the constructor which players need to be AI. If the frame contains an AI, there will be added a button to
 * let the user do the AI move as well as the sliders which indicating the depth (difficulty) of the AI. The frame
 * also contains a menu which lets the user specify the colors of the board and buttons.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class TicTacToeFrame extends JFrame {
    private static final int FRAME_WIDTH = 1400; // Width of the frame.
    private static final int FRAME_HEIGHT = 800; // Height of the frame.
    private static final int MARGIN = 10; // Margin between the components of the panels.
    private static final int AI_BUTTON_WIDTH = 700; // Width of the button which does the AI move.
    private static final int AI_BUTTON_HEIGHT = 70; // Height of the button which does the AI move.

    private final TicTacToe ticTacToe;

    private JPanel boardPanel;
    private JPanel AIButtonPanel;
    private JPanel settingsPanel;
    private JPanel resetPanel;
    private JPanel restartPanel;
    private JPanel quitGamePanel;
    private JPanel gameStatePanel;
    private JPanel rightSidePanel;
    private JPanel titlePanel;

    private BoardComponent boardComponent;

    private JSlider sliderAIOne;
    private JSlider sliderAITwo;

    private JButton resetButton;
    private JButton doAIMoveButton;
    private JButton restartButton;
    private JButton quitGameButton;

    private boolean isPlayerOneAI;
    private boolean isPlayerTwoAI;

    private Font fontBold;
    private Font fontItalic;
    private Font fontBorderTitle;
    private Font fontGameTitle;

    private int seed;

    /**
     * This constructor initializes the frame and shows the BoardComponent, settings panel and game state panel.
     * It takes as arguments the TicTacToe game and booleans whether the players are AI. Furthermore, it sets the color
     * and looks of the components to a nice and easy to read standard.
     *
     * @param isPlayerOneAI boolean indicating whether the first player is an AI.
     * @param isPlayerTwoAI boolean indicating whether the second player is an AI.
     * @param ticTacToe the TicTacToe game the user wants to play.
     * @param seed the seed of the random number generator generating the AI moves.
     */
    public TicTacToeFrame(boolean isPlayerOneAI, boolean isPlayerTwoAI, TicTacToe ticTacToe, int seed) {
        super();
        this.setLayout(new BorderLayout());

        this.ticTacToe = ticTacToe;

        this.isPlayerOneAI = isPlayerOneAI;
        this.isPlayerTwoAI = isPlayerTwoAI;

        // Initialize fonts for the labels etc.
        this.fontBold = new Font("Consolas", Font.BOLD, 20);
        this.fontItalic = new Font("Consolas", Font.ITALIC, 20);
        this.fontBorderTitle = new Font("Consolas", Font.PLAIN, 10);
        this.fontGameTitle = new Font("Consolas", Font.BOLD, 50);

        // Make the tile panel of the frame.
        this.titlePanel = new JPanel();
        JLabel titleLabel = new JLabel("TicTacToe");
        titleLabel.setFont(fontGameTitle);
        titlePanel.add(titleLabel);
        this.add(titlePanel, BorderLayout.NORTH);

        Border compoundBorder = BorderFactory.createCompoundBorder(BorderFactory.createRaisedBevelBorder(), BorderFactory.createLoweredBevelBorder());

        // Make the board panel of the frame.
        createBoardPanel();
        this.boardPanel.setBorder((new TitledBorder(compoundBorder, "TicTacToe board", TitledBorder.CENTER, TitledBorder.TOP)));
        this.add(boardPanel, BorderLayout.CENTER);

        // Make the settings panel of the frame.
        createSettingsPanel();
        this.settingsPanel.setBorder(new TitledBorder(compoundBorder, "Settings", TitledBorder.CENTER, TitledBorder.TOP));

        // Make the game state panel of the frame.
        createGameStatePanel();
        this.gameStatePanel.setBorder(new TitledBorder(compoundBorder, "Game state", TitledBorder.CENTER, TitledBorder.TOP));

        // Add the game state panel and settings panel to the panel on the right side of the frame.
        this.rightSidePanel = new JPanel(new GridLayout(2,1));
        this.rightSidePanel.add(gameStatePanel);
        this.rightSidePanel.add(settingsPanel);

        this.add(rightSidePanel, BorderLayout.EAST);
        this.createMenu();

        this.setSize(FRAME_WIDTH, FRAME_HEIGHT);
        this.setMinimumSize(new Dimension(FRAME_WIDTH, FRAME_HEIGHT));

        // Initialize properties of the frame.
        this.setTitle("TicTacToe");
        this.setLocationRelativeTo(null);
        this.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        this.setVisible(true);

    }

    /**
     * This method initializes the panel which displays the TicTacToe board of the frame.
     *
     */
    public void createBoardPanel() {
        boardPanel = new JPanel();
        boardPanel.setLayout(new BoxLayout(boardPanel, BoxLayout.PAGE_AXIS));
        boardComponent = new BoardComponent(ticTacToe, isPlayerOneAI, isPlayerTwoAI);
        boardPanel.add(boardComponent);

        AIButtonPanel = createAIButtonPanel();
        // Only add AI button if there is an AI.
        if (isPlayerOneAI || isPlayerTwoAI) {
            boardPanel.add(AIButtonPanel, BorderLayout.SOUTH);
        }
    }

    /**
     * This method initializes the panel which displays the settings of the TicTacToe game.
     *
     */
    public void createSettingsPanel() {
        settingsPanel = new JPanel();
        settingsPanel.setLayout(new BoxLayout(settingsPanel, BoxLayout.PAGE_AXIS));

        sliderAIOne = constructSlider();
        sliderAITwo = constructSlider();

        // Only add slider if player one is AI (and use margins between components).
        if (isPlayerOneAI) {
            settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));
            JPanel sliderPanel = new JPanel();
            sliderPanel.setLayout(new BoxLayout(sliderPanel, BoxLayout.LINE_AXIS));
            sliderPanel.add(new JLabel("Depth "+ ticTacToe.getPlayerOneName() + " (AI):"));
            sliderPanel.add(Box.createRigidArea(new Dimension(MARGIN,0)));

            sliderPanel.add(sliderAIOne);
            sliderPanel.setAlignmentX(Component.LEFT_ALIGNMENT);
            sliderPanel.add(Box.createRigidArea(new Dimension(MARGIN,0)));
            settingsPanel.add(sliderPanel);
        }

        // Only add slider if player two is AI (and use margins between components).
        if (isPlayerTwoAI) {
            settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));
            JPanel sliderPanel = new JPanel();
            sliderPanel.setLayout(new BoxLayout(sliderPanel, BoxLayout.LINE_AXIS));
            sliderPanel.add(new JLabel("Depth "+ ticTacToe.getPlayerTwoName() + " (AI):"));
            sliderPanel.add(Box.createRigidArea(new Dimension(MARGIN,0)));

            sliderPanel.add(sliderAITwo);
            sliderPanel.setAlignmentX(Component.LEFT_ALIGNMENT);
            sliderPanel.add(Box.createRigidArea(new Dimension(MARGIN,0)));
            settingsPanel.add(sliderPanel);
        }

        // Create buttons and add them to the panel with a margin between them.
        createResetButton();
        createRestartButton();
        createQuitGameButton();
        settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));
        settingsPanel.add(resetPanel);
        settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));
        settingsPanel.add(restartPanel);
        settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));
        settingsPanel.add(quitGamePanel);
        settingsPanel.add(Box.createRigidArea(new Dimension(0,MARGIN)));

        settingsPanel.setPreferredSize(new Dimension(500, 0));
    }

    /**
     * This method constructs a slider which can indicate the depth of an AI. The value is between 0 and the maximum
     * depth (which is boardSize * boardSize). The initial value is 0, and each boardSize a major Tick is shown.
     *
     * @return the slider which indicates the depth of the AI.
     */
    public JSlider constructSlider() {
        JSlider slider = new JSlider(0, ticTacToe.getBoardSize() * ticTacToe.getBoardSize(), 0);
        slider.setMajorTickSpacing(ticTacToe.getBoardSize());
        slider.setMinorTickSpacing(1);
        slider.setPaintTicks(true);
        slider.setPaintLabels(true);

        return slider;
    }

    /**
     * This method returns the panel which holds the button which performs the AI move. It sets the dimension of the
     * button to the preferred width and height.
     *
     * @return the panel which holds the button which performs the AI move.
     */
    public JPanel createAIButtonPanel() {
        doAIMoveButton = new JButton("Do AI move");
        doAIMoveButton.addActionListener(new AIButtonListener());
        styleButton(doAIMoveButton);

        doAIMoveButton.setPreferredSize(new Dimension(AI_BUTTON_WIDTH, AI_BUTTON_HEIGHT));

        JPanel panel = new JPanel();
        panel.add(doAIMoveButton);
        return panel;
    }

    /**
     * This method constructs the button which lets the user reset the board of the TicTacToe game. It then adds it to
     * a panel and sets the alignment.
     *
     */
    public void createResetButton() {
        resetButton = new JButton("Reset Board");
        styleButton(resetButton);
        resetButton.addActionListener(new ResetButtonListener());

        resetPanel = new JPanel(new BorderLayout());
        resetPanel.add(resetButton);
        resetPanel.setAlignmentX(Component.LEFT_ALIGNMENT);
    }

    /**
     * This method constructs the button which lets the user restart the TicTacToe game. It then adds it to
     * a panel and sets the alignment.
     *
     */
    public void createRestartButton() {
        restartButton = new JButton("Restart Game");
        styleButton(restartButton);
        restartButton.addActionListener(new RestartButtonListener());

        restartPanel = new JPanel(new BorderLayout());
        restartPanel.add(restartButton);
        restartPanel.setAlignmentX(Component.LEFT_ALIGNMENT);
    }

    /**
     * This method constructs the button which lets the user quit GUI of the TicTacToe game. It then adds it to
     * a panel and sets the alignment.
     *
     */
    public void createQuitGameButton() {
        quitGameButton = new JButton("Quit Game");
        styleButton(quitGameButton);
        quitGameButton.addActionListener(new QuitGameButtonListener());

        quitGamePanel = new JPanel(new BorderLayout());
        quitGamePanel.add(quitGameButton);
        quitGamePanel.setAlignmentX(Component.LEFT_ALIGNMENT);
    }

    /**
     * This method constructs the panel which contains information about the current game state. It contains the time
     * elapsed, the name of the players, the name of the player whose turn it currently is and the winner of the game.
     *
     */
    public void createGameStatePanel() {
        gameStatePanel = new JPanel();
        gameStatePanel.setLayout(new GridLayout(5,1));

        // Display current turn player.
        JLabel labelTurnPlayer = new JLabel("Current turn of player:");
        JTextField currentTurnPlayer = boardComponent.getCurrentTurnPlayer();
        JPanel playerPanel = createInfoPanel(currentTurnPlayer, labelTurnPlayer);

        // Display elapsed time.
        JLabel labelTime = new JLabel("Elapsed Time:");
        JTextField time = boardComponent.getCurrentTimePlayedTextField();
        JPanel timePanel = createInfoPanel(time, labelTime);

        // Display current game state / winner.
        JLabel labelWinner = new JLabel("Winner:");
        JTextField winner = boardComponent.getWinningPlayer();
        JPanel winnerPanel = createInfoPanel(winner, labelWinner);

        // Display name player one.
        JLabel playerOne = new JLabel("Player playing with X:");
        String playerOneString = ticTacToe.getPlayerOneName();
        if (isPlayerOneAI) {
            playerOneString = playerOneString + " (AI)";
        }
        JTextField playerOneName = new JTextField(playerOneString);
        JPanel playerOnePanel = createInfoPanel(playerOneName, playerOne);

        // Display name player two.
        JLabel playerTwo = new JLabel("Player playing with O:");
        String playerTwoString = ticTacToe.getPlayerTwoName();
        if (isPlayerTwoAI) {
            playerTwoString = playerTwoString + " (AI)";
        }
        JTextField playerTwoName = new JTextField(playerTwoString);
        JPanel playerTwoPanel = createInfoPanel(playerTwoName, playerTwo);

        // Add all panels to the game state panel.
        gameStatePanel.add(playerOnePanel);
        gameStatePanel.add(playerTwoPanel);
        gameStatePanel.add(playerPanel);
        gameStatePanel.add(timePanel);
        gameStatePanel.add(winnerPanel);

    }

    /**
     * This method constructs the menu bar of the frame. The menu bar lets the user set the color of the buttons and the
     * color of the board. The user can choose between different pre-specified colors.
     *
     */
    public void createMenu() {
        JMenuBar menuBar = new JMenuBar();
        this.setJMenuBar(menuBar);

        int menuLinesID = 0;
        int menuXID = 1;
        int menuOID = 2;
        int buttonForegroundID = 3;
        int buttonBackgroundID = 4;

        // Create menu component for the board colors.
        JMenu menuBoard = new JMenu("Board Color");
        JMenu menuX = new JMenu("X-mark Color");
        JMenu menuO = new JMenu("O-mark Color");
        JMenu menuLines = new JMenu("Board lines Color");

        createMenuItems(menuLines, menuLinesID);
        createMenuItems(menuX, menuXID);
        createMenuItems(menuO, menuOID);
        menuBoard.add(menuLines);
        menuBoard.add(menuX);
        menuBoard.add(menuO);

        // Create menu component for the button colors.
        JMenu buttonMenu = new JMenu("Button Color");
        JMenu buttonForeground = new JMenu("Foreground Color");
        JMenu buttonBackground = new JMenu("Background Color");

        createMenuItems(buttonForeground,buttonForegroundID);
        createMenuItems(buttonBackground,buttonBackgroundID);
        buttonMenu.add(buttonBackground);
        buttonMenu.add(buttonForeground);

        menuBar.add(buttonMenu);
        menuBar.add(menuBoard);
    }

    /**
     * This method adds JMenuItem objects to a JMenu containing multiple colors. It also adds ActionListeners to the
     * JMenuItem objects which perform the right action of the specified component.
     *
     * @param menu the JMenu where the JMenuItem objects need to be added to.
     * @param menuID an ID specifying which menu it is. A 0 indicates the board lines menu, a 1 indicates the X-mark menu,
     *               a 2 indicates the O-mark menu, a 3 indicates the foreground color menu of the buttons and a 4 indicates
     *               background color menu of the buttons.
     */
    public void createMenuItems(JMenu menu, int menuID) {
        // Add multiple colors.
        JMenuItem black = new JMenuItem("Black");
        black.addActionListener(new ColourListener(Color.BLACK, menuID));
        menu.add(black);

        JMenuItem blue = new JMenuItem("Blue");
        blue.addActionListener(new ColourListener(Color.BLUE, menuID));
        menu.add(blue);

        JMenuItem green = new JMenuItem("Green");
        green.addActionListener(new ColourListener(Color.GREEN, menuID));
        menu.add(green);

        JMenuItem magenta = new JMenuItem("Magenta");
        magenta.addActionListener(new ColourListener(Color.MAGENTA, menuID));
        menu.add(magenta);

        JMenuItem orange = new JMenuItem("Orange");
        orange.addActionListener(new ColourListener(Color.ORANGE, menuID));
        menu.add(orange);

        JMenuItem pink = new JMenuItem("Pink");
        pink.addActionListener(new ColourListener(Color.PINK, menuID));
        menu.add(pink);

        JMenuItem red = new JMenuItem("Red");
        red.addActionListener(new ColourListener(Color.RED, menuID));
        menu.add(red);

        JMenuItem white = new JMenuItem("White");
        white.addActionListener(new ColourListener(Color.WHITE, menuID));
        menu.add(white);

        JMenuItem yellow = new JMenuItem("Yellow");
        yellow.addActionListener(new ColourListener(Color.YELLOW, menuID));
        menu.add(yellow);
    }

    /**
     * This method creates and returns a panel which contains the information about the game based on a text field and label.
     * It sets the font and alignment of the label and text field, such that the label is above the text field and that
     * they are center aligned in the panel.
     *
     * @param textField the text field with information.
     * @param label the label with information about the text field.
     * @return the panel which displays the information.
     */
    public JPanel createInfoPanel(JTextField textField, JLabel label) {
        label.setFont(fontBold);

        // Set settings for the text field.
        textField.setEditable(false);
        textField.setFont(fontItalic);
        textField.setForeground(Color.BLACK);
        textField.setBorder(null);
        textField.setHorizontalAlignment(JTextField.CENTER);

        label.setAlignmentX(Component.CENTER_ALIGNMENT);
        textField.setAlignmentX(Component.CENTER_ALIGNMENT);

        // Set settings for the panel.
        JPanel playerPanel = new JPanel();
        playerPanel.setLayout(new BoxLayout(playerPanel, BoxLayout.PAGE_AXIS));
        playerPanel.add(Box.createRigidArea(new Dimension(0, MARGIN)));
        playerPanel.add(label);
        playerPanel.add(textField);
        playerPanel.add(Box.createRigidArea(new Dimension(0, MARGIN)));

        return playerPanel;
    }

    /**
     * This method styles a buttons by setting the font to the fontBold of the object, and making the button black with
     * a white text. Furthermore, it gives the button a gray/dark gray raised BevelBorder.
     *
     * @param button the button which needs to be styled.
     */
    public void styleButton(JButton button) {
        button.setFont(fontBold);
        button.setBackground(Color.BLACK);
        button.setForeground(Color.WHITE);
        button.setFocusable(false);
        button.setBorder(new BevelBorder(BevelBorder.RAISED, Color.GRAY, Color.DARK_GRAY));
    }

    /**
     * This class models a listener which does the AI move of a TicTacToe game if the actionPerformed method is called.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class AIButtonListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            boardComponent.doAIMove(sliderAIOne.getValue(), sliderAITwo.getValue(), seed);
        }
    }

    /**
     * This class models a listener which resets the board of a TicTacToe game if the actionPerformed method is called.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class ResetButtonListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            ticTacToe.reset();
            boardComponent.resetCurrentTimePlayed();
            boardComponent.updateWinningPlayer();
            boardPanel.repaint();
        }
    }

    /**
     * This class models a listener which restarts a PlayerSelectionFrame to respecify the settings of the TicTacToeFrame
     * if the actionPerformed method is called.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class RestartButtonListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            TicTacToeFrame.this.dispose();
            PlayerSelectionFrame playerSelectionFrame = new PlayerSelectionFrame(seed);
        }
    }

    /**
     * This class models a listener which closes the TicTacToeFrame if the actionPerformed method is called and terminates
     * the program.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class QuitGameButtonListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            TicTacToeFrame.this.dispose();
            System.exit(0);
        }
    }

    /**
     * This class models a ActionListener object which sets the colour of different components if the actionPerformed method
     * is called.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class ColourListener implements ActionListener {
        private final Color color;
        private final int componentID;
        private final int menuLinesID;
        private final int menuXID;
        private final int menuOID;
        private final int buttonForegroundID ;
        private final int buttonBackgroundID;

        /**
         * This constructor creates the listener object and specifies the colour to which a certain component need to be
         * set.
         *
         * @param color the color of the component.
         * @param componentID an ID specifying which component it is. A 0 indicates the board lines, a 1 indicates the X-mark,
         *                    a 2 indicates the O-mark, a 3 indicates the foreground color of the buttons and a 4 indicates
         *                    background color of the buttons.
         */
        public ColourListener(Color color, int componentID) {
            this.color = color;
            this.componentID = componentID;
            this.menuLinesID = 0;
            this.menuXID = 1;
            this.menuOID = 2;
            this.buttonForegroundID = 3;
            this.buttonBackgroundID = 4;
        }

        @Override
        public void actionPerformed(ActionEvent e) {
            if (componentID == menuLinesID) {
                boardComponent.setBoardColor(color);
            }

            if (componentID == menuXID) {
                boardComponent.setXColor(color);
            }

            if (componentID == menuOID) {
                boardComponent.setOColor(color);
            }

            boardComponent.repaint();

            if (componentID == buttonForegroundID) {
                doAIMoveButton.setForeground(color);
                quitGameButton.setForeground(color);
                restartButton.setForeground(color);
                resetButton.setForeground(color);
            }

            if (componentID == buttonBackgroundID) {
                doAIMoveButton.setBackground(color);
                quitGameButton.setBackground(color);
                restartButton.setBackground(color);
                resetButton.setBackground(color);
            }
        }
    }
}
