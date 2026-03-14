package Github;

/**
 * This class models a stopwatch to determine the time that has past since a certain event. It holds the start time,
 * the elapsed time since the start of the stopwatch and a boolean whether the stopwatch still runs.
 *
 *  @author 622894je Jesse van der Ende
 */
public class StopWatch {
    private long elapsedTime;
    private long startTime;
    private boolean isRunning;

    /**
     * This constructor constructs a new Stopwatch object by setting the start time and the elapsed time at zero and by
     * sets the stopwatch to stop running.
     */
    public StopWatch() {
        this.reset();
    }

    /**
     * This method start the stopwatch, by setting the isRunning variable to true and setting the start time to the
     * current time in milliseconds. If the stopwatch is already started the method will do nothing.
     */
    public void start() {
        if(isRunning) {
            return;
        }
        isRunning = true;
        startTime = System.currentTimeMillis();
    }

    /**
     * This method stops the stopwatch, by setting the isRunning variable to false and updating the elapsed time. If
     * the stopwatch is already stopped the method will do nothing.
     */
    public void stop() {
        if(!isRunning) {
            return;
        }
        isRunning = false;
        elapsedTime = elapsedTime + System.currentTimeMillis() - startTime;
    }

    /**
     * This method returns the current total elapsed time milliseconds since the stopwatch was started.
     *
     * @return the total elapsed time milliseconds.
     */
    public long getElapsedTime() {
        if(isRunning) {
            return elapsedTime + System.currentTimeMillis() - startTime;
        } else {
            return elapsedTime;
        }
    }

    /**
     * This method resets the stopwatch by setting the isRunning variable to false and setting the elapsed time to zero.
     */
    public void reset() {
        isRunning = false;
        elapsedTime = 0;
    }
}
