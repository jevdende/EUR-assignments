"""
This file contains the code for the Simple Alignment Voting Method (SAVM).

@author 622894je Jesse van der Ende
"""

import numpy as np
from tsml_eval.experiments.experiments import MEMRECORD_INTERVAL
from tsml_eval.utils.experiments import write_clustering_results, timing_benchmark
import glob
from collections import Counter
from tsml_eval.evaluation.metrics import clustering_accuracy_score
from datetime import datetime
from sklearn.metrics import normalized_mutual_info_score
from tsml_eval.utils.memory_recorder import record_max_memory
import time


def normalise_weights(betas):
    """
    This is a static method that normalises the values of a dictionary. Used to normalise the beta's in this class.

    :param betas: the dictionary that needs to be normalised
    :return: the normalised dictionary.
    """
    factor = 1.0 / sum(betas.values())
    weights = {k: v * factor for k, v in betas.items()}
    return weights


class SAVM:
    """
    This class is an implementation of the voting ensemble method of [1]. It can perform four different voting
    methods to combine different clusterings through an alignment process. The four different voting methods are:
    "equal", "weighted", "selective_equal" and "selective_weighted".

    References
    ----------------
    [1] Zhou, Z.-H. & Tang, W. (2006). Clusterer ensemble. Knowledge-Based Systems, 19 (1), 77–83.
    doi: https://doi.org/10.1016/j.knosys.2005.11.003
    """
    def __init__(self,
                 voting_mechanism: str,
                 clusterers_list: list,
                 init_algorithms: list,
                 random_state: int,
                 verbose: bool,
                 select_border=None,
                 ):
        """
        This method initialised the SAVM method.

        :param voting_mechanism: string that gives the voting method. Valid values are: "equal", "weighted",
            "selective_equal" and "selective_weighted".
        :param clusterers_list: list of clusterers to include in the ensemble
        :param init_algorithms: list of initialisation algorithms to include in the ensemble.
        :param random_state: int that represents the random state for the random number generators.
        :param verbose: boolean indicating whether to print additional messages.
        :param select_border: an int specifying the threshold at which the clusterers get excluded from the ensemble
            according to their weight.
        """
        self.voting_mechanism = voting_mechanism
        self.clusterers_list = clusterers_list
        self.init_algorithms = init_algorithms
        self.random_state = random_state
        self.verbose = verbose
        self.select_border = select_border

        self._clusterers_list = [init_algorithm + "-" + clusterer
                                 for init_algorithm in self.init_algorithms
                                 for clusterer in self.clusterers_list]
        self._no_of_clusterers = len(self._clusterers_list)
        self._clusters = None
        self._clusters_list = None
        self._weights_method = self.get_weights_method(voting_mechanism)
        self._random_state = np.random.RandomState(self.random_state)

        self._train_n_cases = None
        self._test_n_cases = None
        self._n_clusters = None

        self._train_indexes_pred = {}
        self._train_labels_pred = {}
        self._train_labels_real = []

        self._test_indexes_pred = {}
        self._test_labels_pred = {}
        self._test_labels_real = []

        if self.select_border is None:
            self._select_border = 1.0 / self._no_of_clusterers
        else:
            self._select_border = self.select_border
        self._betas = None
        self._weights = None

        self._fitted = False
        self._loaded = False

    def equal_voting(self):
        """
        This method constructs weights for the equal voting procedure.

        :return: the weights.
        """
        return {clusterer: 1.0 / len(self._betas) for clusterer in self._betas.keys()}

    def weighted_voting(self):
        """
        This method constructs weights for the weighted voting procedure.

        :return: the weights.
        """
        return normalise_weights(self._betas)

    def selective_equal_voting(self):
        """
        This method constructs weights for the selective-equal voting procedure.

        :return: the weights.
        """
        weights = normalise_weights(self._betas)
        t = self._no_of_clusterers

        for clusterer_name, clusterer_weight in weights.items():
            if clusterer_weight < self._select_border:
                weights[clusterer_name] = 0
            else:
                weights[clusterer_name] = self._select_border

        return normalise_weights(weights)

    def selective_weighted_voting(self):
        """
        This method constructs weights for the selective-weighted voting procedure.

        :return: the weights.
        """
        weights = normalise_weights(self._betas)

        for clusterer_name, clusterer_weight in weights.items():
            if clusterer_weight < self._select_border:
                weights[clusterer_name] = 0

        return normalise_weights(weights)

    def load(self, results_path, dataset, resample_id):
        """
        This method loads the data for a certain dataset and resample_id into the object.

        :param results_path: path to read the results from.
        :param dataset: name of the dataset.
        :param resample_id: resample_id of the results.
        :return:
        """
        if self._loaded:
            self._train_indexes_pred = {}
            self._train_labels_pred = {}
            self._train_labels_real = []

            self._test_indexes_pred = {}
            self._test_labels_pred = {}
            self._test_labels_real = []
        if self._loaded and self.verbose:
            print("Data already loaded. Overwriting existing loaded data.")

        train_files = []
        test_files = []
        for clusterer in self._clusterers_list:
            split_clusterer = clusterer.split('-', 1)
            init_algorithm = split_clusterer[0]
            distance_clusterer = split_clusterer[1]

            clusterer_train_file = glob.glob(f"{results_path}/{init_algorithm}/{distance_clusterer}/**/"
                                             f"{dataset}/train*{resample_id}.csv", recursive=True)
            clusterer_test_file = glob.glob(f"{results_path}/{init_algorithm}/{distance_clusterer}/**/"
                                            f"{dataset}/test*{resample_id}.csv", recursive=True)

            if len(clusterer_train_file) == 0:
                raise FileNotFoundError(f"Train file with resample {resample_id} for dataset {dataset} not found for "
                                        f"clusterer {clusterer}.")
            if len(clusterer_test_file) == 0:
                raise FileNotFoundError(f"Test file with resample {resample_id} for dataset {dataset} not found for "
                                        f"clusterer {clusterer}.")

            train_files.extend(clusterer_train_file)
            test_files.extend(clusterer_test_file)

        for j in range(len(self._clusterers_list)):
            clusterer = self._clusterers_list[j]

            # Get the train data:
            with open(train_files[j]) as file:
                lines = file.readlines()

                # Get the number of cases in the train set and number of clusters:
                if j == 0:
                    self._train_n_cases = len(lines) - 3
                    self._n_clusters = len(np.unique([lines[i + 3].split(",")[0] for i in range(self._train_n_cases)]))

                train_index_pred = [[] for i in range(self._n_clusters)]
                train_label_pred = []

                for i in range(self._train_n_cases):
                    line = lines[i + 3].split(",")

                    # Get the predicted cluster labels by the clusterer and construct a clusters object which contains
                    # indexes of the datapoints for each respective cluster.
                    cluster = int(line[1])
                    train_index_pred[cluster].append(i)
                    train_label_pred.append(cluster)

                    # Get the real labels from the dataset.
                    if j == 0:
                        label = int(line[0])
                        self._train_labels_real.append(label)

                self._train_indexes_pred[clusterer] = train_index_pred
                self._train_labels_pred[clusterer] = train_label_pred

            # Get the test data:
            with open(test_files[j]) as file:
                lines = file.readlines()

                # Get the number of cases in the test set:
                if j == 0:
                    self._test_n_cases = len(lines) - 3

                test_index_pred = [[] for i in range(self._n_clusters)]
                test_label_pred = []

                for i in range(self._test_n_cases):
                    line = lines[i + 3].split(",")

                    # Get the predicted cluster labels by the clusterer and construct a clusters object which contains
                    # indexes of the datapoints for each respective cluster.
                    cluster = int(line[1])
                    test_index_pred[cluster].append(i)
                    test_label_pred.append(cluster)

                    # Get the real labels from the dataset
                    if j == 0:
                        label = int(line[0])
                        self._test_labels_real.append(label)

                self._test_indexes_pred[clusterer] = test_index_pred
                self._test_labels_pred[clusterer] = test_label_pred
        self._loaded = True

    def get_baseline_clusterer(self, method):
        """
        This method gets the baseline clustering method. Three different options are available: "min" selects the
        clusterer with the lowest beta,  "max" selects the clusterer with the highest beta and "random" selects randomly.

        :param method: a string indicating which baseline clusterer method to use.
        :return: the method corresponding to the string
        """
        if method == "min":
            return min(self._betas, key=self._betas.get)
        elif method == "max":
            return max(self._betas, key=self._betas.get)
        elif method == "random":
            # Only choose from the clusterers who have actually been selected.
            return self._random_state.choice([k for k, v in self._weights.items() if v > 0])
        elif method in self._clusterers_list:
            return method
        else:
            raise ValueError(
                f"The value provided for baseline_clusterer: {method} is "
                f"invalid. Make sure the string is one of the following formats: 'init_algorithm'-'clusterer', "
                f"'random', 'max' or 'min'"
            )

    def fit(self, split):
        """
        This method calculates the weights according to the correct method for a specific split.

        :param split: a string indicating which split should be used for the weights.
        :return:
        """
        if not self._loaded:
            raise RuntimeError("Data is not loaded yet!")

        if split == "TRAIN":
            self._construct_betas(self._train_labels_pred)
        elif split == "TEST":
            self._construct_betas(self._test_labels_pred)
        else:
            raise ValueError("The provided split must either be 'TRAIN' or 'TEST'.")

        if self._fitted and self.verbose:
            print("Ensemble method is already fitted. Overwriting existing fit.")

        self._weights = self._weights_method()
        self._fitted = True

    def predict(self, baseline_clusterer, split):
        """
        This method constructs the final clusters for a certain split and baseline clusterer for the SAVM method.

        :param baseline_clusterer: the name of the baseline clusterer to use.
        :param split: the split to predict.
        :return: the final clusters of the method.
        """
        if not self._fitted:
            raise RuntimeError("Ensemble method is not fitted yet!")

        if split == "TRAIN":
            n_cases = self._train_n_cases
            matches = self.align(self._train_indexes_pred, baseline_clusterer)
        elif split == "TEST":
            n_cases = self._test_n_cases
            matches = self.align(self._test_indexes_pred, baseline_clusterer)
        else:
            raise ValueError("The provided split must either be 'TRAIN' or 'TEST'.")

        # Initialise dictionaries.
        final_clusters = {i: [] for i in range(self._n_clusters)}
        max_votes = [-1] * n_cases
        cluster_indexes = [-1] * n_cases

        # Perform voting method.
        for index, clusters in matches.items():
            votes = self.get_votes(clusters)
            for datapoint in range(n_cases):
                current_vote = votes[datapoint]

                if current_vote > max_votes[datapoint]:
                    max_votes[datapoint] = current_vote
                    cluster_indexes[datapoint] = index

        # Assign datapoints to the final cluster.
        for datapoint in range(n_cases):
            assigned_cluster = cluster_indexes[datapoint]

            if assigned_cluster in final_clusters.keys():
                final_clusters[assigned_cluster].append(datapoint)
            else:
                final_clusters[assigned_cluster] = [datapoint]

        return final_clusters

    def count(self, cluster1, cluster2):
        """
        This method counts the number of overlapping datapoints in two clusters.

        :param cluster1: the first cluster.
        :param cluster2: the second cluster.
        :return: the number of overlapping datapoints in the two clusters.
        """
        if len(cluster1) != len(np.unique(cluster1)) or len(cluster2) != len(np.unique(cluster2)):
            raise Exception("Clusters must contain unique data points.")

        return sum(np.in1d(cluster1, cluster2))

    def overlap(self, clusters_A, clusters_B):
        """
        This method computes the overlap matrix between two clusterings, i.e. the number of overlapping datapoints
        between each combination of clusters.

        :param clusters_A: the first clustering.
        :param clusters_B: the second clustering.
        :return: the overlap matrix.
        """
        # Construct matrix.
        matrix = []
        for cluster1 in clusters_A:
            column = []
            for cluster2 in clusters_B:
                column.append(self.count(cluster1, cluster2))

            column = np.array(column)
            matrix.append(column)

        # Convert to numpy array.
        matrix = np.array(matrix)
        return matrix

    def match(self, clusters_A, clusters_B, name_clusterer_A, name_clusterer_B, match):
        """
        This method matches all the clusters in two clusterings with the most overlapping datapoints. It adds this match
        to an existing matching, such that recursive calls create a matching of a whole ensemble of clusterings.

        :param clusters_A: the first clustering.
        :param clusters_B: the second clustering.
        :param name_clusterer_A: the name of the first clustering.
        :param name_clusterer_B: the name of the second clustering.
        :param match: the current matching.
        :return: the match dictionary.
        """

        overlap_matrix = self.overlap(clusters_A, clusters_B)
        gamma = 0

        while gamma < len(clusters_B):
            coordinates = np.unravel_index(np.argmax(overlap_matrix), overlap_matrix.shape)
            index_cluster1 = coordinates[0]
            index_cluster2 = coordinates[1]

            cluster1 = clusters_A[index_cluster1]
            cluster2 = clusters_B[index_cluster2]

            # Set elements to -1 thereby 'deleting' the rows and columns that are already matched.
            overlap_matrix[index_cluster1, :] = -1
            overlap_matrix[:, index_cluster2] = -1

            if index_cluster1 in match.keys():
                match[index_cluster1][name_clusterer_B] = cluster2
            else:
                match[index_cluster1] = {name_clusterer_A: cluster1, name_clusterer_B: cluster2}

            gamma = gamma + 1

        return match

    def align(self, clusters_list, baseline_clusterer):
        """
        This method aligns clusters in an ensemble of clusterings by using the match function. Returns a dictionary that
        contains the aligned clusters.

        :param clusters_list: the dictionary of clusterings to use in the alignment process.
        :param baseline_clusterer: the selected baseline clusterer.
        :return: the matches of all clusters in the ensemble.
        """
        matches = {}

        baseline_clusters = clusters_list[baseline_clusterer]

        for clusterer_B, clusters_B in clusters_list.items():
            if clusterer_B == baseline_clusterer:
                continue
            # Optimization: if the weights are 0 we do not align as it does not affect the outcome.
            elif self._weights[clusterer_B] == 0:
                continue
            matches = self.match(baseline_clusters, clusters_B, baseline_clusterer, clusterer_B, matches)

        return matches

    def _construct_betas(self, cluster_predictions):
        """
        This method constructs the betas for the different clusterers.

        :param cluster_predictions: dictionary containing the predictions of the clusterers in the ensemble
        :return: a dictionary containing the betas for the clusterers.
        """
        betas = {}
        t = len(cluster_predictions)
        for clusterer_A, prediction_A in cluster_predictions.items():
            beta_A = 0
            # Compute beta.
            for clusterer_B, prediction_B in cluster_predictions.items():
                if clusterer_A == clusterer_B:
                    continue
                beta_A = beta_A + normalized_mutual_info_score(prediction_A, prediction_B)
            beta_A = beta_A / (t - 1)

            # Add to dictionary.
            betas[clusterer_A] = beta_A

        self._betas = betas

    def get_weights_method(self, weights_method):
        """
        This method gets the correct weight method according to a specific string. Valid values are: "equal",
        "weighted", "selective_equal" and "selective_weighted".

        :param weights_method: string specifying the weights method.
        :return: the method corresponding to the weights method.
        """
        if weights_method == "equal":
            return self.equal_voting
        elif weights_method == "weighted":
            return self.weighted_voting
        elif weights_method == "selective_equal":
            return self.selective_equal_voting
        elif weights_method == "selective_weighted":
            return self.selective_weighted_voting
        else:
            raise ValueError(
                f"The value provided for voting_mechanism: {weights_method} is "
                f"invalid. The following are a list of valid voting mechanism "
                f"strings: equal, weighted, selective_equal, selective_weighted."
            )

    def get_votes(self, clusters):
        """
        This method returns the votes according to the weights method. Must be called after get_weights_method.

        :param clusters: the clusters to return the votes for.
        :return: the votes.
        """
        votes = Counter()
        for clusterer_name, cluster in clusters.items():
            for datapoint in cluster:
                votes.update({datapoint: self._weights[clusterer_name]})
        return votes

    def run_savm(self, results_path, write_to, dataset_name, baseline_clusterer_method, resample_id,
                 fit_split="TRAIN", predict_split="BOTH"):
        """
        This method runs the SAVM method for a specific dataset.

        :param results_path: the path to read the results from.
        :param write_to: the path to write the results to.
        :param dataset_name: the name of the dataset.
        :param baseline_clusterer_method: the method for selecting the baseline clusterer.
        :param resample_id: resample id of the data.
        :param fit_split: the split to fit the data on. Valid values are "TRAIN" or "TEST"
        :param predict_split:  the split to predict the data for. . Valid values are "TRAIN", "TEST" or "BOTH"
        :return:
        """

        # Load the data
        self.load(results_path, dataset_name, resample_id)

        # Fit the data by computing weights.
        mem_usage, fit_time = record_max_memory(
            self.fit,
            args=(fit_split,),
            interval=MEMRECORD_INTERVAL / 10,
            return_func_time=True,
        )

        # Get the baseline clusterer.
        chosen_baseline_clusterer = self.get_baseline_clusterer(baseline_clusterer_method)
        if self.verbose:
            print("The chosen baseline is:", chosen_baseline_clusterer)

        # Predict and write the results.
        if predict_split == "BOTH":
            self.predict_and_write_single_split("TRAIN", write_to, fit_time, mem_usage, dataset_name, resample_id,
                                                chosen_baseline_clusterer, baseline_clusterer_method)
            self.predict_and_write_single_split("TEST", write_to, fit_time, mem_usage, dataset_name, resample_id,
                                                chosen_baseline_clusterer, baseline_clusterer_method)
        else:
            self.predict_and_write_single_split(predict_split, write_to, fit_time, mem_usage, dataset_name, resample_id,
                                                chosen_baseline_clusterer, baseline_clusterer_method)

    def predict_and_write_single_split(self, split, write_to, fit_time, mem_usage, dataset_name, resample_id,
                                       chosen_baseline_clusterer, baseline_clusterer_method):
        """
        This method predict and writes the results for a single dataset in the tsml format.

        :param split: the split to predict for.
        :param write_to: the path to write to.
        :param fit_time: the time that it took to fit in milliseconds.
        :param mem_usage: the memory usage during the method.
        :param dataset_name: the name of the dataset.
        :param resample_id: the resample id of the data.
        :param chosen_baseline_clusterer: the baseline clusterer that has been chosen,
        :param baseline_clusterer_method: the method that selected the baseline clusterer.
        :return: None.
        """
        if split == "TRAIN":
            n_cases = self._train_n_cases
            class_labels = self._train_labels_real
        elif split == "TEST":
            n_cases = self._test_n_cases
            class_labels = self._test_labels_real
        else:
            raise ValueError("The provided predict split must either be 'TRAIN' or 'TEST'.")

        start = int(round(time.time() * 1000))
        final_predictions = self.predict(chosen_baseline_clusterer, split)
        predict_time = int(round(time.time() * 1000)) - start

        # Construct vectors for the tsml format.
        preds = np.empty(n_cases, dtype=int)
        for cluster, index in final_predictions.items():
            preds[index] = int(cluster)

        probs = np.zeros((len(preds), self._n_clusters), dtype=int)
        probs[np.arange(len(preds), dtype=int), preds] = 1

        # Get accuracy and comments for the file
        test_acc = clustering_accuracy_score(class_labels, preds)
        first_comment = f"Generated by run_ensemble_experiments on {datetime.now().strftime('%m/%d/%Y, %H:%M:%S')}."
        second = (f"Clusterers used: {str(self._clusterers_list)}. Baseline method: {baseline_clusterer_method}. "
                  f"Chosen baseline clusterer: {chosen_baseline_clusterer}")

        benchmark = timing_benchmark(random_state=resample_id)

        # Write results for the test set
        write_clustering_results(
            preds,
            probs,
            class_labels,
            self.voting_mechanism,
            dataset_name,
            write_to + "/" + baseline_clusterer_method,
            full_path=False,
            split=split,
            resample_id=resample_id,
            time_unit="MILLISECONDS",
            first_line_comment=first_comment,
            parameter_info=second,
            clustering_accuracy=test_acc,
            benchmark_time=benchmark,
            n_classes=self._n_clusters,
            n_clusters=self._n_clusters,
            fit_time=fit_time,
            predict_time=predict_time,
            memory_usage=mem_usage
        )
