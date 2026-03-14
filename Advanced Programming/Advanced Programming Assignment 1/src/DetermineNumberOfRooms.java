import java.util.*;

/**
 * This class provides a method to determine the number of rooms needed for a schedule of Movies.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public final class DetermineNumberOfRooms {
    /**
     * This method determines the number of rooms needed in a certain schedule of Movies.
     *
     * @param movieList the Movies which are part of the schedule.
     * @return the number of rooms needed for the schedule.
     */
    public static int numberOfRooms(List<Movie> movieList) {
        Event[] eventArray = new Event[movieList.size()*2];

        // Add all events to an array, where an event is either a start (with value 1) or end (with value -1) of a Movie.
        int count = 0;
        for (Movie movie : movieList) {
            eventArray[count] = new Event(movie.getStartTime(), 1);
            eventArray[count + 1] = new Event(movie.getEndTime(), -1);

            count = count + 2;
        }


        MergeSorter.sort(eventArray, Comparator.comparing(Event::getFirstValue));
        int currentNumberOfRooms = 0;
        int numberOfRoomsNeeded = 0;

        // Determine maximum number of Movies who are playing at the same time.
        for (Event event : eventArray) {
            currentNumberOfRooms += event.getSecondValue();

            if (currentNumberOfRooms > numberOfRoomsNeeded) {
                numberOfRoomsNeeded = currentNumberOfRooms;
            }
        }

        return numberOfRoomsNeeded;
    }
}
