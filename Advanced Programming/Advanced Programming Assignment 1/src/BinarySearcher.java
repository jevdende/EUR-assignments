import java.util.ArrayList;
import java.util.List;
import java.util.function.Function;

/**
 * This class provides methods to find the highest rated object whose String representation starts with a certain character
 * in an array. The methods use a binary search algorithm, and it is assumed that each object has a String representation
 * and a rating. Furthermore, it is assumed that the objects are ordered in the lexicographical order of the first
 * letter of the String representation. If multiple String representations have the same first letter, then the
 * objects are ordered in the order of their rating.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public final class BinarySearcher {
    /**
     * This method searches for the highest rated object whose String representation starts with a certain character
     * in a sorted array. The array needs to be sorted first by the lexicographical order of the first letter of the
     * String representation, and then by rating. It only searches between specific indexes and returns the index of the
     * object found in the array. If there is no object whose String representation starts with the specified character,
     * it returns the value -1. Note that if two objects start with the same character en have the same rating, it will
     * return the index of the object which has the highest index.
     *
     * @param array the array of objects.
     * @param low the lower-bound of the indexes which need to be searched.
     * @param high the upper-bound of the indexes which need to be searched.
     * @param startLetter the start character of the String representation of the objects which needs to be searched for.
     * @param objectToString the function that extracts the String representation from objects.
     * @param <V> the type of the objects.
     * @return the index of the highest rated object whose String representation starts with the specified character. If no
     * String representation starts with the specified character, it returns the value -1.
     */
    public static <V> int search (V[] array, int low, int high, char startLetter, Function<V,String> objectToString) {
        if (low <= high) {
            int mid = (low + high) / 2;
            String movieTitle = objectToString.apply(array[mid]);

            // If there is still an object starting with the startletter in the array after the current object,we keep on searching.
            if (movieTitle.startsWith(String.valueOf(startLetter)) && mid + 1 < array.length && objectToString.apply(array[mid + 1]).startsWith(String.valueOf(startLetter)) ) {
                return search(array, mid + 1, high, startLetter, objectToString);
            } else if (movieTitle.startsWith(String.valueOf(startLetter))) {
                return mid;
            } else if (movieTitle.compareTo(String.valueOf(startLetter)) < 0) {
                return search(array, mid + 1, high, startLetter, objectToString);
            } else {
                return search(array, low, mid - 1, startLetter, objectToString);
            }
        } else {
            return -1;
        }
    }

    /**
     * This method returns a list of the highest rated objects whose String representation starts with a specified
     * character. If there is no object whose String representation starts with the specified character, it returns an
     * empty list.
     *
     * @param array the array of objects.
     * @param startLetter the start character of the String representation of the objects which needs to be searched for.
     * @param objectToString the function that extracts the String representation from objects.
     * @param objectToDouble the function that extracts the rating from objects.
     * @param <V> the type of the objects.
     * @return a list of the highest rated objects whose String representation starts with the specified character. If no
     * String representation starts with the specified character, it returns an empty list.
     */
    public static <V> List<V> findHighestRated(V[] array, char startLetter, Function<V,String> objectToString, Function<V,Double> objectToDouble) {
        int index = BinarySearcher.search(array, 0, array.length - 1 , startLetter, objectToString);
        List<V> list = new ArrayList<>();

        if (index == -1) {
            return list;
        }

        list.add(array[index]);
        double highestRating = objectToDouble.apply(array[index]);

        // If there is another object with the same rating, add it to the list.
        for (int i = index - 1; i >= 0; i--) {
            if (objectToDouble.apply(array[i]) == highestRating) {
                list.add(array[i]);
            } else {
                break;
            }
        }

        return list;
    }
}
