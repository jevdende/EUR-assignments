import java.util.*;

/**
 * This class provides methods to find the sequence of Movies from a certain start Movie whose rating sums up to the
 * highest number in a topologically sorted DirectedGraph<Movie>. It is also possible to find the highest rated sequence
 * of Movies, while adhering to a time constraint.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public final class LongestPathFinder {
    /**
     * This method provides the predecessors of Movies in the highest rated path from a certain start Movie to all the
     * other Movies in a topologically sorted DirectedGraph<Movie>. If it desired to have a maximum duration of the path,
     * it is possible to specify this.
     *
     * @param directedGraph the weighted topologically sorted graph whose nodes represent the Movies and the arcs represent
     *                      if it is possible to watch one Movie after the other. The weight of the arcs represent the
     *                      rating of the destination.
     * @param startMovie the Movie at which the path needs to start.
     * @param maxLength the maximum duration of the path of Movies in minutes (inclusive). Provide a negative integer if no maximum
     *                  duration is desired.
     * @return a map entry with both as key and as value a map. The key is a map who has as keys the Movies and as values
     * the predecessor Movies in the highest rated path. The value is a map who has as keys the Movies and as values the
     * longest distance from the start Movie to the Movie of the corresponding key.
     * @throws IllegalArgumentException if the start Movie is not present in the graph.
     */
    public static Map.Entry<Map<Movie,Movie>,Map<Movie,Double>> findAllLongestPaths(DirectedGraph<Movie> directedGraph, Movie startMovie, int maxLength) throws IllegalArgumentException {
        if (!directedGraph.getNodes().contains(startMovie)) {
            throw new IllegalArgumentException("Unable to find a longest path from a movie that is not in the graph.");
        }

        List<Movie> movieList = directedGraph.getNodes();

        Map<Movie,Double> longestDistances = new HashMap<>();
        Map<Movie,Movie> predecessors = new HashMap<>();

        // Set every distance to minus infinity, except the distance of the start movie.
        longestDistances.put(startMovie, 0.0);
        int indexOfStartMovie = movieList.indexOf(startMovie);
        for (int i = indexOfStartMovie + 1; i < movieList.size(); i++) {
            longestDistances.put(directedGraph.getNodes().get(i), Double.NEGATIVE_INFINITY);
        }

        for (int i = indexOfStartMovie; i < movieList.size(); i++) {
            List<DirectedGraphArc<Movie>> outArcs = directedGraph.getOutArcs(movieList.get(i));
            for (DirectedGraphArc<Movie> arc : outArcs) {
                Movie movieFrom = arc.getFrom();
                Movie movieTo = arc.getTo();
                double weight = arc.getWeight();

                if (longestDistances.get(movieTo) < longestDistances.get(movieFrom) + weight && (movieTo.getEndTime() - startMovie.getStartTime() <= maxLength || maxLength < 0)) {
                    longestDistances.put(movieTo, longestDistances.get(movieFrom) + weight);
                    predecessors.put(movieTo, movieFrom);
                }
            }
        }

        return Map.entry(predecessors,longestDistances);
    }

    /**
     * This method provides the highest rated path from a certain start Movie in a topologically sorted
     * DirectedGraph<Movie>. If it desired to have a maximum duration of the path, it is possible to specify this.
     *
     * @param directedGraph the weighted topologically sorted graph whose nodes represent the Movies and the arcs represent
     *                      if it is possible to watch one Movie after the other. The weight of the arcs represent the
     *                      rating of the destination.
     * @param startMovie the Movie at which the path needs to start.
     * @param maxLength the maximum duration of the path of Movies in minutes (inclusive). Provide a negative integer if no maximum
     *                  duration is desired.
     * @return the sequence of Movies with the highest total rating.
     * @throws IllegalArgumentException if the start Movie is not present in the graph.
     */
    public static List<Movie> findLongestPath(DirectedGraph<Movie> directedGraph, Movie startMovie, int maxLength) throws IllegalArgumentException {
        if (!directedGraph.getNodes().contains(startMovie)) {
            throw new IllegalArgumentException("Unable to find a longest path from a movie that is not in the graph.");
        }

        Map.Entry<Map<Movie,Movie>,Map<Movie,Double>> entry = findAllLongestPaths(directedGraph, startMovie, maxLength);
        Map<Movie,Movie> predecessors = entry.getKey();
        Map<Movie,Double> longestDistances = entry.getValue();

        // Find the highest rated path
        double maxDistance= 0;
        Movie bestEndPoint = startMovie;
        for (Movie movie:longestDistances.keySet()) {
            double currentDistance = longestDistances.get(movie);
            if (currentDistance > maxDistance) {
                maxDistance = currentDistance;
                bestEndPoint = movie;
            }
        }

        // Construct the highest rated path;
        List<Movie> optimalPath = new ArrayList<>();
        optimalPath.add(bestEndPoint);
        Movie currentMovie = bestEndPoint;
        while (!currentMovie.equals(startMovie)) {
            currentMovie = predecessors.get(currentMovie);
            optimalPath.add(currentMovie);
        }

        // Reverse the order so that the start Movie of the path is listed first.
        Collections.reverse(optimalPath);

        return optimalPath;
    }

    /**
     * This method returns the summed of rating of a list of movies. If the list is empty, it will return 0.
     *
     * @param path the list of movies whose rating needs to be summed up.
     * @return the total sum of the ratings from the movies in the list.
     */
    public static double findRatingOfPath(List<Movie> path) {
        double sum = 0;
        for (Movie movie : path) {
            sum = sum + movie.getImdbRating();
        }
        return sum;
    }
}

