import java.util.Objects;

/**
 * This class models a movie. It holds the title, the time at which the movie starts, the duration of the
 * movie and the IMDB rating of the movie.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class Movie {
    private final String title;
    private final double imdbRating;
    private final int duration;
    private final int startTime;


    /**
     * This constructor stores the title, IMDB rating, duration and the scheduled start time of the movie.
     *
     * @param title the title of the movie.
     * @param imdbRating the IMDB rating of the movie.
     * @param duration the duration of the movie in minutes.
     * @param startTime the scheduled start time of the movie in minutes.
     */
    public Movie(String title, double imdbRating, int duration, int startTime) {
        this.title = title;
        this.imdbRating = imdbRating;
        this.duration = duration;
        this.startTime = startTime;
    }

    /**
     * This method returns the title of the movie.
     *
     * @return the title of the movie.
     */
    public String getTitle() {
        return title;
    }

    /**
     * This method returns the IMDB rating of the movie.
     *
     * @return the IMDB rating of the movie.
     */
    public double getImdbRating() {
        return imdbRating;
    }

    /**
     * This method returns the duration of the movie.
     *
     * @return the duration of the movie in minutes.
     */
    public int getDuration() {
        return duration;
    }

    /**
     * This method returns the scheduled start time of the movie.
     *
     * @return the scheduled start time of the movie in minutes.
     */
    public int getStartTime() {
        return startTime;
    }

    /**
     * This method returns the time at which the movie ends.
     *
     * @return the end time of the movie in minutes.
     */
    public int getEndTime() {
        return startTime + duration;
    }

    /**
     * This method returns the first character of the title of the movie.
     *
     * @return the first character of the title of the movie.
     */
    public String getFirstCharacter() {
        return this.title.substring(0,1);
    }

    @Override
    public String toString(){
        return this.getTitle() + ": " + this.getImdbRating();
    }

    @Override
    public boolean equals(Object o) {
        if (this == o){
            return true;
        }
        if (!(o instanceof Movie)) {
            return false;
        }
        Movie movie = (Movie) o;
        return Double.compare(movie.imdbRating, imdbRating) == 0 && duration == movie.duration && startTime == movie.startTime && Objects.equals(title, movie.title);
    }

    @Override
    public int hashCode() {
        return Objects.hash(title, imdbRating, duration, startTime);
    }
}
