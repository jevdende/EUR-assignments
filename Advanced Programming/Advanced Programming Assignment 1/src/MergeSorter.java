import java.util.Arrays;
import java.util.Comparator;

/**
 * This class provides methods to sort arrays by using a merge sorting algorithm.
 *
 * @author 622894je Jesse van der Ende
 *
 */
public final class MergeSorter {

    /**
     * This method sorts an array of objects by an order defined by a comparator.
     *
     * @param array the array of objects that needs to be sorted.
     * @param comparator the comparator which gives the order in which the objects of the array need to be sorted.
     * @param <V> the type of the parameter which needs to be sorted.
     */
    public static <V> void sort(V[] array, Comparator<V> comparator) {
        if (array.length <= 1) {
            return;
        }

        V[] firstArray = Arrays.copyOfRange(array, 0, array.length / 2);
        V[] secondArray = Arrays.copyOfRange(array, array.length / 2, array.length);

        sort(firstArray, comparator);
        sort(secondArray, comparator);

        merge(firstArray, secondArray, array , comparator);
    }

    /**
     * This method combines two sorted arrays and sorts them into another array. The order in which the objects from the
     * arrays need to be sorted is specified by a comparator.
     *
     * @param firstArray the first sorted array which needs to be combined with second array.
     * @param secondArray the second sorted array which need to be combined with the first array.
     * @param array the array which stores the combined order of the first and second array.
     * @param comparator the comparator which gives the order in which the objects of the arrays need to be sorted.
     * @param <V> the type of the parameter which needs to be sorted.
     * @throws IllegalArgumentException if the array which stores the combined order is not of the right size.
     */
    public static <V> void merge(V[] firstArray, V[] secondArray, V[] array, Comparator<V> comparator) throws IllegalArgumentException {
        if (firstArray.length + secondArray.length != array.length) {
            throw new IllegalArgumentException("The array which stores the combined order is not of the right size");
        }

        int iFirst = 0;
        int iSecond = 0;
        int j = 0;

        // Compare the elements in two arrays with each other, until all the elements of either one of the arrays is compared.
        while (iFirst < firstArray.length && iSecond < secondArray.length) {
            if (comparator.compare(firstArray[iFirst], secondArray[iSecond]) < 0) {
                array[j] = firstArray[iFirst];
                iFirst++;
            } else {
                array[j] = secondArray[iSecond];
                iSecond++;
            }
            j++;
        }

        // Add the elements which are not yet compared to the array.
        while (iFirst < firstArray.length){
            array[j] = firstArray[iFirst];
            iFirst++;
            j++;
        }

        while (iSecond < secondArray.length){
            array[j] = secondArray[iSecond];
            iSecond++;
            j++;
        }

    }
}
