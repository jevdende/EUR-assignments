import java.nio.file.Paths;
import java.util.*;
import java.util.function.Function;

/**
 * This class provides a Main class to run the exercises of the first assignment of the programming course Advanced
 * Programming (minor) at the Erasmus School of Economics.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public class Main {
    public static void main(String[] args) {
        long[][] runTimes = new long[5][5];
        int maxTimeBetweenMovies = 15;
        int maxLength = 360;

        for(int i = 1; i <=5; i++) {
            List<Movie> movieList = new ArrayList<>();
            try (Scanner scanner = new Scanner(Paths.get("movies_"+ i +".csv"))) {
                scanner.nextLine();
                while (scanner.hasNextLine()) {
                    String row = scanner.nextLine();
                    String[] movieString = row.split(";");

                    String movieTitle = movieString[0];
                    double movieRating = Double.parseDouble(movieString[1]);
                    int movieDuration = Integer.parseInt(movieString[2]);
                    int movieStartTime = Integer.parseInt(movieString[3]);

                    movieList.add(new Movie(movieTitle, movieRating, movieDuration, movieStartTime));
                }
            } catch (Exception e) {
                System.out.println("Error: " + e.getMessage());
            }

            System.out.println("Results for movie schedule movies_"+ i +".csv:");
            runTimes[i-1][0] = questionA(movieList);
            runTimes[i-1][1] = questionB(movieList);
            runTimes[i-1][2] = questionD(movieList, maxTimeBetweenMovies);
            runTimes[i-1][3] = questionE(movieList, maxTimeBetweenMovies, maxLength);
            runTimes[i-1][4] = questionF(movieList);


        }

        String[] questionArray = {"A", "B", "D", "E", "F"};
        for (int i = 0; i <= 4; i++) {
            System.out.println("Run time in milliseconds of question " + questionArray[i] + ": " + runTimes[0][i] + " " + runTimes[1][i] + " " + runTimes[2][i] + " " + runTimes[3][i] + " " + runTimes[4][i]);
        }
    }

    /**
     * This method runs the code to answer question A of the assignment. It prints out the first 50 Movies of the sorted
     * movie order and returns the running time of the algorithm in milliseconds.
     *
     * @param movieList the movieList which is needed to answer the question.
     * @return the running time of the algorithm in milliseconds.
     */
    public static long questionA(List<Movie> movieList) {
        Movie[] movieArray = movieList.toArray(new Movie[0]);
        // Sort movies in order of starting time.
        Comparator<Movie> compStartTime = Comparator.comparing(Movie::getStartTime);
        StopWatch stopWatch = new StopWatch();
        stopWatch.start();
        MergeSorter.sort(movieArray, Comparator.comparing(Movie::getStartTime));
        stopWatch.stop();
        System.out.println("A). First 50 Movies in order of starting time: " + Arrays.toString(Arrays.copyOfRange(movieArray,0,50)));
        System.out.println("----------------------------------------------------------------------------------------");

        return stopWatch.getElapsedTime();
    }

    /**
     * This method runs the code to answer question B of the assignment. It prints out the highest rated Movies starting
     * with the letter M and returns the running time of the algorithm in milliseconds.
     *
     * @param movieList the movieList with all the Movie objects corresponding with the correct dataset.
     * @return the running time of the algorithm in milliseconds.
     */
    public static long questionB(List<Movie> movieList) {
        Movie[] movieArray = movieList.toArray(new Movie[0]);
        // Find the highest rated movies starting with the letter M.
        Comparator<Movie> compTitleAndRating= Comparator.comparing(Movie::getFirstCharacter).thenComparing(Movie::getImdbRating);
        Function<Movie,String> movieToTitle = Movie::getTitle;
        Function<Movie,Double> movieToRating = Movie::getImdbRating;
        StopWatch stopWatch = new StopWatch();
        stopWatch.start();
        MergeSorter.sort(movieArray, compTitleAndRating);
        List<Movie> highestRatedMovies = BinarySearcher.findHighestRated(movieArray,'M', movieToTitle, movieToRating);
        stopWatch.stop();
        System.out.println("B). Highest rated movies starting with the letter M: " + highestRatedMovies);
        System.out.println("----------------------------------------------------------------------------------------");

        return stopWatch.getElapsedTime();
    }

    /**
     * This method runs the code to answer question D of the assignment. It prints out the sequence of movies with the
     * highest total rating as well, as the total rating of this path. Furthermore, it returns the running time of the
     * algorithm in milliseconds.
     *
     * @param movieList the movieList with all the Movie objects corresponding with the correct dataset.
     * @return the running time of the algorithm in milliseconds.
     */
    public static long questionD(List<Movie> movieList, int maxTimeBetweenMovies) {
        Movie[] movieArray = movieList.toArray(new Movie[0]);

        // Construct graph with start node to speed up algorithm.
        DirectedGraph<Movie> directedGraph = new DirectedGraph<>();
        Movie start = new Movie("Start", 0, 0,0);
        directedGraph.addNode(start);
        MergeSorter.sort(movieArray, Comparator.comparing(Movie::getStartTime));
        for (Movie movie: movieArray) {
            directedGraph.addNode(movie);
        }

        for (Movie movie: movieArray) {
            directedGraph.addArc(start, movie, 0);
        }
        // Add edges.
        for (int i = 0; i < movieArray.length; i++) {
            for (int j = i + 1; j < movieArray.length; j++) {
                if (movieArray[i].getEndTime() < movieArray[j].getStartTime() && movieArray[j].getStartTime() - movieArray[i].getEndTime() <= maxTimeBetweenMovies) {
                    directedGraph.addArc(movieArray[i], movieArray[j], movieArray[i].getImdbRating());
                }
            }
        }

        StopWatch stopWatch = new StopWatch();
        stopWatch.start();
        List<Movie> longestPath = LongestPathFinder.findLongestPath(directedGraph, start, -1);
        stopWatch.stop();
        System.out.println("D). Sequence of movies with the highest total rating:" + longestPath);
        System.out.printf("Sum of ratings: %.1f", LongestPathFinder.findRatingOfPath(longestPath));
        System.out.println();
        System.out.println("----------------------------------------------------------------------------------------");

        return stopWatch.getElapsedTime();
    }

    /**
     * This method runs the code to answer question E of the assignment. It prints out the sequence of movies with the
     * highest total rating which is shorter than 6 hours, as well as the total rating of this path. Furthermore, it
     * returns the running time of the algorithm in milliseconds.
     *
     * @param movieList the movieList with all the Movie objects corresponding with the correct dataset.
     * @param maxLength the maximum duration of the movie sequence in minutes.
     * @return the running time of the algorithm in milliseconds.
     */
    public static long questionE(List<Movie> movieList, int maxTimeBetweenMovies, int maxLength) {
        Movie[] movieArray3 = movieList.toArray(new Movie[0]);

        // Construct graph.
        DirectedGraph<Movie>  directedGraph = new DirectedGraph<>();
        MergeSorter.sort(movieArray3, Comparator.comparing(Movie::getStartTime));
        for (Movie movie: movieArray3) {
            directedGraph.addNode(movie);
        }
        // Add edges.
        for (int i = 0; i < movieArray3.length; i++) {
            for (int j = i + 1; j < movieArray3.length; j++) {
                if (movieArray3[i].getEndTime() < movieArray3[j].getStartTime() && movieArray3[j].getStartTime() - movieArray3[i].getEndTime() <= maxTimeBetweenMovies) {
                    directedGraph.addArc(movieArray3[i], movieArray3[j], movieArray3[i].getImdbRating());
                }
            }
        }

        // Compute the longest paths with every movie as starting point, then determine which one is the longest.
        StopWatch stopWatch = new StopWatch();
        stopWatch.start();
        double maxRating = 0;
        List<Movie> longestPath = new ArrayList<>();
        for (Movie movie: movieArray3) {
            List<Movie> path = LongestPathFinder.findLongestPath(directedGraph, movie, maxLength);
            double totalRating = LongestPathFinder.findRatingOfPath(path);
            if (totalRating > maxRating){
                maxRating = totalRating;
                longestPath = path;
            }
        }
        stopWatch.stop();
        System.out.println("E). Sequence of movies with the highest total rating that is under 6 hours long:" + longestPath);
        System.out.printf("Sum of ratings: %.1f", LongestPathFinder.findRatingOfPath(longestPath));
        System.out.println();
        System.out.println("----------------------------------------------------------------------------------------");

        return stopWatch.getElapsedTime();
    }

    /**
     * This method runs the code to answer question F of the assignment. It prints out the number of rooms needed for
     * the movie schedule and returns the running time of the algorithm in milliseconds.
     *
     * @param movieList the movieList with all the Movie objects corresponding with the correct dataset.
     * @return the running time of the algorithm in milliseconds.
     */
    public static long questionF(List<Movie> movieList) {
        StopWatch stopWatch = new StopWatch();
        stopWatch.start();
        int numberOfRooms =  DetermineNumberOfRooms.numberOfRooms(movieList);
        stopWatch.stop();
        System.out.println("F). Number of rooms needed: " + numberOfRooms);
        System.out.println("----------------------------------------------------------------------------------------");

        return stopWatch.getElapsedTime();
    }
}
