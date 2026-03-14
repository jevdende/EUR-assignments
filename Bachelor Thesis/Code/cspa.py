"""
This file contains the code for the Cluster-based Similarity Partitioning Algorithm (CSPA).

@author 622894je Jesse van der Ende
"""

import os
import time

os.environ["MKL_NUM_THREADS"] = "1"  # must be done before numpy import!!
os.environ["NUMEXPR_NUM_THREADS"] = "1"  # must be done before numpy import!!
os.environ["OMP_NUM_THREADS"] = "1"  # must be done before numpy import!!

from tsml_eval.experiments.experiments import MEMRECORD_INTERVAL
from tsml_eval.utils.experiments import write_clustering_results, timing_benchmark, load_experiment_data
from tsml_eval.utils.memory_recorder import record_max_memory

import numpy as np
from sklearn.cluster import KMeans
import glob
from tsml_eval.evaluation.metrics import clustering_accuracy_score
from datetime import datetime
import pymetis
from sklearn.metrics import davies_bouldin_score


class CSPA:
    """
    This class is an implementation of the Cluster-based Similarity Partitioning Algorithm (CSPA) of [1]. It contains
    two different methods for the final  clustering procedure: K-Means and METIS.

    References
    ----------------
    [1] Strehl, A. & Ghosh, J. (2002, 01). Cluster ensembles - a knowledge reuse framework for combining
    multiple partitions. Journal of Machine Learning Research, 3 , 583–617. doi: 10.1162/
    153244303321897735
    """
    def __init__(self, dataset, clusterers_list, init_algorithms, clusterer_results_path, cluster_method, resample_id, seed, num_clusterers, data_path):
        """
        This method initialises the parameters for the CSPA procedure.

        :param dataset: the name of the dataset to perform CSPA on.
        :param clusterers_list: the list of clusterers in the ensemble.
        :param init_algorithms: the initialisation algorithms of the clusterers to include in the ensemble.
        :param clusterer_results_path: the path of the results to read from.
        :param cluster_method: the final clustering method. Should be "K-Means" or "METIS".
        :param resample_id: the resample id of the data.
        :param seed: the seed for the random component of the algorithms.
        :param num_clusterers: number of clusterers to include in the ensemble.
        :param data_path: the path to read the data from, primarily used to compute final accuracies of the ensemble
            method and for the ensemble selection method.
        """

        self.dataset = dataset
        self.clusterers_list = clusterers_list
        self.init_algorithms = init_algorithms
        self.clusterer_results_path = clusterer_results_path
        self.cluster_method = cluster_method
        self.resample_id = resample_id
        self.seed = seed
        self.num_clusterers = num_clusterers
        self.data_path = data_path

        self._clusterers_list = [init_algorithm + "-" + clusterer
                                 for init_algorithm in self.init_algorithms
                                 for clusterer in self.clusterers_list]
        self._cluster_method = self.get_cluster_method(self.cluster_method)

        self.train_n_cases = 0
        self.test_n_cases = 0
        self.n_clusters = 0
        self.X_train, self.X_test = self.load_X_data()

        self.train_clusterer_predictions = None
        self.train_labels = None
        self.test_clusterer_predictions = None
        self.test_labels = None
        self.load_ensemble_data()

        self.train_coassoc_matrix = None
        self.test_coassoc_matrix = None

        self.train_sel_clusterer_predictions, self.test_sel_clusterer_predictions = self.select_clusterers()

    def get_cluster_method(self, cluster_method):
        """
        This method selects the correct final clustering method according to the specified string.

        :param cluster_method: the final clustering method. Should be "K-Means" or "METIS".
        :return: the final clustering method.
        """
        if cluster_method == "METIS":
            return self.split_graph
        elif cluster_method == "K-Means":
            return self.cluster_coassociation_matrix
        else:
            Exception("Format for clustering the coassociation matrix is not valid. Must be one of the following strings:"
                      "'METIS', 'K-Means")

    def load_X_data(self):
        """
        This method loads the data into arrays for the test and train set.

        :return: the time series of the train set, labels of the train set, time series of the test set and labels of
            the test set.
        """

        X_train, y_train, X_test, y_test, resample = load_experiment_data(
            self.data_path, self.dataset, self.resample_id, False
        )
        return np.array(X_train).squeeze(axis=1), np.array(X_test).squeeze(axis=1)

    def select_clusterers(self):
        """
        This method selects the predictions of the clusterers with the highest Davies-Bouldin score. Number of
        clusterers to select is specified by self.num_clusterers.

        :return: the predictions of the selected clusterers for both the test and train set.
        """

        # Select the clusterers.
        db_scores = {}
        for i in range(len(self.train_clusterer_predictions)):
            preds = self.train_clusterer_predictions[i]
            if len(np.unique(preds)) == 1:
                db_scores[i] = np.inf
            else:
                db_scores[i] = davies_bouldin_score(self.X_train, self.train_clusterer_predictions[i])

        sorted_clusterers = sorted(db_scores, key=db_scores.get)
        selected_clusterers = sorted_clusterers[0:self.num_clusterers]

        # Get the predictions of the selected clusterers for the test and train set.
        train_selected_clusterer_predictions = []
        test_selected_clusterer_predictions = []

        for selected_clusterer in selected_clusterers:
            train_selected_clusterer_predictions.append(self.train_clusterer_predictions[selected_clusterer])
            test_selected_clusterer_predictions.append(self.test_clusterer_predictions[selected_clusterer])

        return train_selected_clusterer_predictions, test_selected_clusterer_predictions

    def load_ensemble_data(self):
        """
        Load the data of the ensemble members for the specified dataset. Loads the predictions for each individual
        clusterer for both the train and test set.

        :return: None.
        """

        # Get the files
        train_files = []
        test_files = []
        for clusterer in self._clusterers_list:
            split_clusterer = clusterer.split('-', 1)
            init_algorithm = split_clusterer[0]
            distance_clusterer = split_clusterer[1]

            clusterer_train_file = glob.glob(f"{self.clusterer_results_path}/{init_algorithm}/{distance_clusterer}/**/"
                                             f"{self.dataset}/train*{self.resample_id}.csv", recursive=True)
            clusterer_test_file = glob.glob(f"{self.clusterer_results_path}/{init_algorithm}/{distance_clusterer}/**/"
                                            f"{self.dataset}/test*{self.resample_id}.csv", recursive=True)

            if len(clusterer_train_file) == 0:
                raise FileNotFoundError(f"Train file with resample {self.resample_id} for dataset {self.dataset} not "
                                        f"found for clusterer {clusterer}.")
            if len(clusterer_test_file) == 0:
                raise FileNotFoundError(f"Test file with resample {self.resample_id} for dataset {self.dataset} not "
                                        f"found for clusterer {clusterer}.")

            train_files.extend(clusterer_train_file)
            test_files.extend(clusterer_test_file)

        # Get the predictions for the train set.
        first_run = True
        clusterer_predictions = []
        train_labels = []
        for clusterer_file in train_files:
            with open(clusterer_file) as file:
                lines = file.readlines()
                # Get the number of cases in the train set and number of clusters:
                if first_run:
                    self.train_n_cases = len(lines) - 3
                    self.n_clusters = len(np.unique([lines[i + 3].split(",")[0] for i in range(self.train_n_cases)]))

                label_pred = []

                for i in range(self.train_n_cases):
                    line = lines[i + 3].split(",")

                    # Get the predicted cluster labels by the clusterer.
                    cluster = int(line[1])
                    label_pred.append(cluster)

                    # Get the real labels from the dataset.
                    if first_run:
                        label = int(line[0])
                        train_labels.append(label)

                first_run = False

                clusterer_predictions.append(np.array(label_pred))

        self.train_clusterer_predictions = clusterer_predictions
        self.train_labels = train_labels

        # Get the predictions for the test set.
        first_run = True
        clusterer_predictions = []
        test_labels = []
        for clusterer_file in test_files:
            with open(clusterer_file) as file:
                lines = file.readlines()
                # Get the number of cases in the train set and number of clusters:
                if first_run:
                    self.test_n_cases = len(lines) - 3

                label_pred = []

                for i in range(self.test_n_cases):
                    line = lines[i + 3].split(",")

                    # Get the predicted cluster labels by the clusterer.
                    cluster = int(line[1])
                    label_pred.append(cluster)

                    # Get the real labels from the dataset.
                    if first_run:
                        label = int(line[0])
                        test_labels.append(label)

                first_run = False

                clusterer_predictions.append(np.array(label_pred))

        self.test_clusterer_predictions = clusterer_predictions
        self.test_labels = test_labels

    def construct_coassociation_matrices(self):
        """
        Construct the coassociation matrix for the ensemble for both the train and test set. The matrix is stored in the
        self.train_coassoc_matrix and self.test_coassoc_matrix variables.

        :return: None
        """
        # Construct coassociation matrix for the train set
        train_coassoc_matrix = np.zeros((self.train_n_cases, self.train_n_cases), dtype=int)

        for labels in self.train_sel_clusterer_predictions:
            for i in range(self.train_n_cases):
                for j in range(self.train_n_cases):
                    if labels[i] == labels[j]:
                        train_coassoc_matrix[i, j] += 1

        self.train_coassoc_matrix = train_coassoc_matrix

        # Construct coassociation matrix for the test set
        test_coassoc_matrix = np.zeros((self.test_n_cases, self.test_n_cases), dtype=int)

        for labels in self.test_sel_clusterer_predictions:
            for i in range(self.test_n_cases):
                for j in range(self.test_n_cases):
                    if labels[i] == labels[j]:
                        test_coassoc_matrix[i, j] += 1

        self.test_coassoc_matrix = test_coassoc_matrix

    def construct_graph(self, coassoc_matrix):
        """
        Construct the graph representation of a coassociation matrix such that it can be used for the METIS algorithm.

        :param coassoc_matrix: the matrix to represent in a graph.
        :return: the xadj, adjncy and eweights lists for the pymetis.part_graph method.
        """

        n_cases = coassoc_matrix.shape[0]

        xadj = [0]
        adjncy = []
        eweights = []
        for i in range(n_cases):
            neighbours = np.where(coassoc_matrix[i] > 0)[0]
            xadj.append(xadj[-1] + len(neighbours))
            adjncy.extend(neighbours)
            eweights.extend(coassoc_matrix[i, neighbours])

        return xadj, adjncy, eweights

    def split_graph(self, coassoc_matrix):
        """
        This method splits the graph of the coassociation matrix into the correct number of clusters by using the METIS
        algorithm

        :param coassoc_matrix: the coassociation matrix to split the graph for.
        :return: the final clusters produced by the split.
        """
        xadj, adjncy, eweights = self.construct_graph(coassoc_matrix)
        n_cuts, labels = pymetis.part_graph(self.n_clusters, xadj=xadj, adjncy=adjncy, eweights=eweights)

        return labels

    def cluster_coassociation_matrix(self, coassoc_matrix):
        """
        This method clusters the rows of the coassociation matrix  into the correct number of clusters by using K-Means.

        :param coassoc_matrix: the coassociation matrix to cluster
        :return:
        """
        # Apply KMeans on the co-association matrix
        kmeans = KMeans(n_clusters=self.n_clusters, random_state=self.seed).fit(coassoc_matrix)
        return kmeans.labels_

    def run_cspa(self, write_to):
        """
        This method runs the CSPA method for one dataset as specified in the initialisation. It predicts and writes the
        results

        :param write_to: the path to write the results to.
        :return: None
        """

        # Construct coassociation matrices.
        mem_usage, fit_time = record_max_memory(
            self.construct_coassociation_matrices,
            args=(),
            interval=MEMRECORD_INTERVAL / 10,
            return_func_time=True,
        )

        # Predict and write for the train and test set respectively.
        self.predict_and_write_single_split("TRAIN", write_to, fit_time, mem_usage, self.dataset, self.resample_id)
        self.predict_and_write_single_split("TEST", write_to, fit_time, mem_usage, self.dataset, self.resample_id)

    def predict_and_write_single_split(self, split, write_to, fit_time, mem_usage, dataset_name, resample_id):
        """
        This method predicts and writes a single split of the CSPA method in the tsml format.

        :param split: the split to predict. Should be "TRAIN" or "TEST".
        :param write_to: the path to write the results to.
        :param fit_time: the computation time to construct the coassociation matrices.
        :param mem_usage: the memory usage during the construction of the coassociation matrices.
        :param dataset_name: the name of the dataset to predict.
        :param resample_id: the resample id of the data.
        :return: None.
        """

        # Initialise the parameters for the correct split.
        if split == "TRAIN":
            n_cases = self.train_n_cases
            class_labels = self.train_labels
            coassoc_matrix = self.train_coassoc_matrix
            X = self.X_train
        elif split == "TEST":
            n_cases = self.test_n_cases
            class_labels = self.test_labels
            coassoc_matrix = self.test_coassoc_matrix
            X = self.X_test
        else:
            raise ValueError("The provided predict split must either be 'TRAIN' or 'TEST'.")

        # Predict the clusters with the correct clustering method.
        start = int(round(time.time() * 1000))
        preds = self._cluster_method(coassoc_matrix)
        predict_time = int(round(time.time() * 1000)) - start

        # Construct the vectors for the tsml format.
        probs = np.zeros((len(preds), self.n_clusters), dtype=int)
        probs[np.arange(len(preds), dtype=int), preds] = 1

        # Compute the accuracy and Davies-Bouldin scores
        acc = clustering_accuracy_score(class_labels, preds)
        db = davies_bouldin_score(X, preds)
        first_comment = f"Generated by run_ensemble_experiments on {datetime.now().strftime('%m/%d/%Y, %H:%M:%S')}."
        second = f"{db}; Clusterers used: {str(self._clusterers_list)}."

        benchmark = timing_benchmark(random_state=resample_id)

        # Write results for the specified set.
        write_clustering_results(
            preds,
            probs,
            class_labels,
            self.cluster_method + str(self.num_clusterers),
            dataset_name,
            write_to,
            full_path=False,
            split=split,
            resample_id=resample_id,
            time_unit="MILLISECONDS",
            first_line_comment=first_comment,
            parameter_info=second,
            clustering_accuracy=acc,
            benchmark_time=benchmark,
            n_classes=self.n_clusters,
            n_clusters=self.n_clusters,
            fit_time=fit_time,
            predict_time=predict_time,
            memory_usage=mem_usage
        )
