import javax.swing.*;
import javax.swing.border.EtchedBorder;
import javax.swing.border.TitledBorder;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;


/**
 * This class models a frame which lets the user specify the settings of the TicTacToe game in a TicTacToeFrame. It lets
 * the user specify which player is an AI, what the names of the players are and what the size of the board is.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class PlayerSelectionFrame extends JFrame {
    private static final int FRAME_WIDTH = 500; // Width of the PlayerSelectionFrame.
    private static final int FRAME_HEIGHT = 300; // Heigth of the PlayerSelectionFrame.
    private static final int MARGIN = 20; // Margin between components.

    private JButton advanceButton;

    private JRadioButton selectPlayerOne;
    private JRadioButton selectAIOne;
    private JRadioButton selectPlayerTwo;
    private JRadioButton selectAITwo;

    private ButtonGroup buttonGroupOne;
    private ButtonGroup buttonGroupTwo;

    private JPanel mainPanel;
    private JPanel playerOnePanel;
    private JPanel playerTwoPanel;
    private JPanel choicePanel;
    private JPanel advancePanel;
    private JPanel sliderPanel;

    private JTextField textAreaPlayerOne;
    private JTextField textAreaPlayerTwo;

    private JSlider sliderBoardSize;

    private boolean isPlayerOneAI;
    private boolean isPlayerTwoAI;

    private int seed;

    /**
     * This constructor initializes the PlayerSelectionFrame by creating the different panels which lets the user specify
     * which player is an AI, what the names of the players are and what the size of the board is. It also constructs
     * a button which advances to a TicTacToeFrame containing these settings.
     *
     */
    public PlayerSelectionFrame(int seed) {
        this.seed = seed;

        // Make player panels.
        playerOnePanel = createPanelOne();
        playerTwoPanel = createPanelTwo();
        setButtonSettings();

        // Combine the player panels into one panel.
        choicePanel = new JPanel();
        choicePanel.add(playerOnePanel);
        choicePanel.add(playerTwoPanel);

        // Create the other panels with the slider and advance button.
        advancePanel = createAdvancePanel();
        sliderPanel = createSliderPanel();

        // Construct the main panel.
        mainPanel = new JPanel();
        mainPanel.setLayout(new BoxLayout(mainPanel, BoxLayout.PAGE_AXIS));
        mainPanel.add(choicePanel);
        mainPanel.add(sliderPanel);
        mainPanel.add(advancePanel);

        this.add(mainPanel);

        // Initialize properties of the frame.
        this.setSize(FRAME_WIDTH,FRAME_HEIGHT);
        this.setTitle("Game settings");
        this.setLocationRelativeTo(null);
        this.setResizable(false);
        this.setVisible(true);
        this.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
    }

    /**
     * This method creates and returns the panel which contains the setting choices for the first player. It allows the
     * user to specify if the player is an AI and what the name of the player is.
     *
     * @return the panel which contains the setting choices for the first player.
     */
    public JPanel createPanelOne() {
        // Create buttons.
        selectPlayerOne = new JRadioButton("Player");
        selectAIOne = new JRadioButton("AI");
        buttonGroupOne = new ButtonGroup();
        buttonGroupOne.add(selectPlayerOne);
        buttonGroupOne.add(selectAIOne);

        // Add listeners.
        selectPlayerOne.addActionListener(new PlayerListener());
        selectAIOne.addActionListener(new PlayerListener());
        selectPlayerOne.setSelected(true);

        // Construct panel.
        JPanel panel = new JPanel();
        panel.setLayout(new BoxLayout(panel, BoxLayout.PAGE_AXIS));
        panel.setBorder(new TitledBorder(new EtchedBorder(), "Player One:"));

        panel.add(selectPlayerOne);
        panel.add(selectAIOne);

        // Construct text field.
        int textFieldWith = 10;
        JLabel textLabel = new JLabel("Name: ");
        textAreaPlayerOne = new JTextField(textFieldWith);
        textAreaPlayerOne.setText("Player One");

        // Add components to the panel.
        panel.add(Box.createRigidArea(new Dimension(0, MARGIN)));
        panel.add(textLabel);
        panel.add(textAreaPlayerOne);

        return panel;
    }

    /**
     * This method creates and returns the panel which contains the setting choices for the second player. It allows the
     * user to specify if the player is an AI and what the name of the player is.
     *
     * @return the panel which contains the setting choices for the second player.
     */
    public JPanel createPanelTwo() {
        // Create buttons.
        selectPlayerTwo = new JRadioButton("Player");
        selectAITwo = new JRadioButton("AI");
        buttonGroupTwo = new ButtonGroup();
        buttonGroupTwo.add(selectPlayerTwo);
        buttonGroupTwo.add(selectAITwo);

        // Add listeners.
        selectPlayerTwo.addActionListener(new PlayerListener());
        selectAITwo.addActionListener(new PlayerListener());
        selectPlayerTwo.setSelected(true);

        // Construct panel.
        JPanel panel = new JPanel();
        panel.setLayout(new BoxLayout(panel, BoxLayout.PAGE_AXIS));
        panel.setBorder(new TitledBorder(new EtchedBorder(), "Player Two:"));

        panel.add(selectPlayerTwo);
        panel.add(selectAITwo);

        // Construct text field.
        int textFieldWith = 10;
        JLabel textLabel = new JLabel("Name: ");
        textAreaPlayerTwo = new JTextField(textFieldWith);
        textAreaPlayerTwo.setText("Player Two");

        // Add components to the panel.
        panel.add(Box.createRigidArea(new Dimension(0, MARGIN)));
        panel.add(textLabel);
        panel.add(textAreaPlayerTwo);

        return panel;
    }

    /**
     * This method creates and returns the panel which contains the setting choices for board. It allows the
     * user to specify the board size by a slider
     *
     * @return the panel which contains the setting choices for the board.
     */
    public JPanel createSliderPanel() {
        JPanel panel = new JPanel();
        panel.setBorder(new TitledBorder(new EtchedBorder(), "Board size:", TitledBorder.CENTER, TitledBorder.TOP));

        int minSliderValue = 3;
        int maxSliderValue = 9;

        sliderBoardSize = new JSlider(minSliderValue, maxSliderValue, minSliderValue);
        sliderBoardSize.setMajorTickSpacing(minSliderValue);
        sliderBoardSize.setMinorTickSpacing(1);
        sliderBoardSize.setPaintTicks(true);
        sliderBoardSize.setPaintLabels(true);
        panel.add(sliderBoardSize);

        JPanel panel2 = new JPanel();
        panel2.setLayout(new BoxLayout(panel2, BoxLayout.LINE_AXIS));
        panel2.add(Box.createHorizontalGlue());
        panel2.add(panel);
        panel2.add(Box.createHorizontalGlue());

        return panel2;
    }

    /**
     * This method creates and returns the panel which contains a button to advance and construct a TicTacToeFrame with
     * the specified settings in the other panels.
     *
     * @return the panel which contains a button to advance.
     */
    public JPanel createAdvancePanel() {
        JPanel panel = new JPanel();

        advanceButton = new JButton("OK");
        advanceButton.addActionListener(new AdvanceListener());
        panel.add(advanceButton);

        return panel;
    }

    /**
     * This class creates a listener which sets the variables which hold which player is an AI. Every time the listeners
     * actionPerformed method is called, the variables will but updated in the right way.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class PlayerListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            setButtonSettings();
        }
    }

    /**
     * This class creates a listener which launches a new TicTacToeFrame. Every time the listeners
     * actionPerformed method is called, the PlayerSelectionFrame will be closed and a TicTacToeFrame will be launched
     * with the corresponding settings from the PlayerSelectionFrame.
     *
     * @author 622894je Jesse van der Ende
     *
     */
    private class AdvanceListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            PlayerSelectionFrame.this.dispose();
            String playerOneName = textAreaPlayerOne.getText();
            String playerTwoName = textAreaPlayerTwo.getText();
            int boardSize = sliderBoardSize.getValue();

            TicTacToe ticTacToe = new TicTacToe(boardSize, playerOneName, playerTwoName);

            TicTacToeFrame frame = new TicTacToeFrame(isPlayerOneAI, isPlayerTwoAI, ticTacToe, seed);
        }
    }

    /**
     * This method updates the variables which hold which player is an AI by looking at the currently selected buttons in
     * the PlayerSelectionFrame.
     *
     */
    public void setButtonSettings() {
        isPlayerOneAI = !selectPlayerOne.isSelected();
        isPlayerTwoAI = !selectPlayerTwo.isSelected();
    }
}
