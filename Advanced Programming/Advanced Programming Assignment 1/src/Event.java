/**
 * This class provides a simple way to link two integer values together.
 *
 *  @author 622894je Jesse van der Ende
 */
public class Event {
    private final int firstValue;
    private final int secondValue;

    /**
     * This constructor stores the first and second value that needs to be linked.
     *
     * @param firstValue the first value that needs to be linked.
     * @param secondValue the second value that needs to be linked.
     */
    public Event(int firstValue, int secondValue) {
        this.firstValue = firstValue;
        this.secondValue = secondValue;
    }

    /**
     * This method provides the first value that needs to be linked.
     *
     * @return the first value that needs to be linked.
     */
    public int getFirstValue() {
        return firstValue;
    }

    /**
     * This method provides the second value that needs to be linked.
     *
     * @return the second value that needs to be linked.
     */
    public int getSecondValue() {
        return secondValue;
    }
}
