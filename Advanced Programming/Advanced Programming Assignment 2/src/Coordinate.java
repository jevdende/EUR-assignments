import java.util.Objects;

/**
 * This class models a two-dimensional integer coordinate. It holds the x- and y-value of the coordinate. Furthermore, the equals
 * and hashCode methods are implemented, such that two Coordinate objects with the same x- and y-values can be properly
 * compared.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class Coordinate {
    private final int xCoordinate;
    private final int yCoordinate;

    /**
     * This constructor stores the x- and y-value of the coordinate.
     *
     * @param xCoordinate the x-value of the coordinate.
     * @param yCoordinate the y-value of the coordinate.
     */
    public Coordinate(int xCoordinate, int yCoordinate) {
        this.xCoordinate = xCoordinate;
        this.yCoordinate = yCoordinate;
    }

    /**
     * This method returns the value of x of the coordinate,
     *
     * @return the x-value of the coordinate.
     */
    public int getXCoordinate() {
        return xCoordinate;
    }

    /**
     * This method returns the value of y of the coordinate,
     *
     * @return the y-value of the coordinate.
     */
    public int getYCoordinate() {
        return yCoordinate;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Coordinate)) return false;
        Coordinate that = (Coordinate) o;
        return xCoordinate == that.xCoordinate && yCoordinate == that.yCoordinate;
    }

    @Override
    public int hashCode() {
        return Objects.hash(xCoordinate, yCoordinate);
    }

    @Override
    public String toString() {
        return "(x-value, y-value) = (" + this.xCoordinate + ", " + this.yCoordinate + ").";
    }
}
