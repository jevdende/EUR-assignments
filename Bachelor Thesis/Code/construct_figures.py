"""
This class constructs the different figures and tables for the thesis. This file must be run after the
run_ensemble_experiments.py and run_distance_experiments.py files to ensure that all results are present.

@author 622894je Jesse van der Ende
"""

import pandas as pd
import numpy as np
import os
import glob

from tsml_eval.evaluation.multiple_estimator_evaluation import evaluate_clusterers_from_file
import networkx as nx
import matplotlib.pyplot as plt
from clustering_utils import RESULTS_PATH, FIGURES_PATH, DATASETS, CLUSTERERS, INIT_ALGORITHMS, TABLES_PATH, L_VALUES, DATA_PATH, RESAMPLE_ID


def single_init_algorithm(results_path, figures_path, clusterers, datasets, eval_name):
    """
    This method constructs the result figures on the train and test set for a list of clusterers for a single
    initialisation algorithm.

    :param results_path: path of the results to read from. Should include the directory to the initialisation algorithm.
    :param figures_path: path to write the figures to.
    :param clusterers: the list of clusterers which should be included in the graph.
    :param datasets: list of the datasets to write the results for.
    :param eval_name: name of the directory of the figures.
    :return: None.
    """

    # Get the files:
    test_files = []
    train_files = []
    estimator_names = []
    for dataset in datasets:
        for clusterer in clusterers:
            test_files.extend(glob.glob(f"{results_path}/{clusterer}/Predictions/{dataset}/testResample0.csv"))
            train_files.extend(glob.glob(f"{results_path}/{clusterer}/Predictions/{dataset}/trainResample0.csv"))
            estimator_names.append(clusterer.split("-")[-1].upper())

    # Make directory for the path of the figures.
    if not os.path.exists(figures_path):
        os.makedirs(figures_path)

    # Construct the files.
    evaluate_clusterers_from_file(test_files, figures_path, eval_name=eval_name + "_TEST", estimator_names=estimator_names)
    evaluate_clusterers_from_file(train_files, figures_path, eval_name=eval_name + "_TRAIN", estimator_names=estimator_names)


def kmeans_vs_kmedoids(results_path, figures_path, init_alg_clusterers, datasets, eval_name):
    """
    This method constructs the result figures on the train and test set for kmeans methods against kemoids methods.

    :param results_path: path of the results to read from.
    :param figures_path: path to write the figures to.
    :param init_alg_clusterers: the list of clusterers which should be included in the graph. Should include
        initialisation algorithm prior to the clustering name separated with a "-".
    :param datasets: list of the datasets to write the results for.
    :param eval_name: name of the directory of the figures.
    :return: None.
    """

    # Get the files:
    test_files = []
    train_files = []
    estimator_names = []
    for dataset in datasets:
        for init_alg_clusterer in init_alg_clusterers:
            test_files.extend(glob.glob(f"{results_path}/{init_alg_clusterer}/Predictions/{dataset}/testResample0.csv"))
            train_files.extend(glob.glob(f"{results_path}/{init_alg_clusterer}/Predictions/{dataset}/trainResample0.csv"))

            init_alg = init_alg_clusterer.split("/")[0]
            clusterer_distance = init_alg_clusterer.split("/")[1]
            clusterer = clusterer_distance.split("-")[0]
            distance = clusterer_distance.split("-")[-1].upper()
            if "KMeans" in clusterer:
                clusterer = "k-means"
            else:
                clusterer = "k-medoids"
            estimator_names.append(clusterer + "-" + distance)

    # Make directory for the path of the figures.
    if not os.path.exists(figures_path):
        os.makedirs(figures_path)

    # Construct the files.
    evaluate_clusterers_from_file(test_files, figures_path, eval_name=eval_name + "_TEST", estimator_names=estimator_names)
    evaluate_clusterers_from_file(train_files, figures_path, eval_name=eval_name + "_TRAIN", estimator_names=estimator_names)


def cspa_accuracies(results_path, cspa_clusterer, L_values, datasets):
    """
    This method gets the average accuracy of the CSPA method across all datasets and returns them for multiple values
    of L.

    :param results_path: path of the results to read from.
    :param cspa_clusterer: which clusterer performed the final clustering. Should be METIS or K-Means.
    :param L_values: values of L to get the accuracies from.
    :param datasets: list of datasets to get the accuracy from.
    :return: dictionary of average accuracies for the different values in L_values. Returns two dictionaries: one for
        the test set and one for the train set.
    """

    # Get the files.
    test_files = []
    train_files = []

    for dataset in datasets:
        for l in L_values:
            test_files.append(f"{results_path}/cspa/{cspa_clusterer}{l}/Predictions/{dataset}/testResample0.csv")
            train_files.append(f"{results_path}/cspa/{cspa_clusterer}{l}/Predictions/{dataset}/trainResample0.csv")

    train_accuracies = {l: [] for l in L_values}
    test_accuracies = {l: [] for l in L_values}

    # Get the accuracies.
    for train_file in train_files:
        with open(train_file) as file:
            lines = file.readlines()

            line1 = lines[0]
            line3 = lines[2]

            k = int(line1.split(",")[1][len(cspa_clusterer):])
            acc = float(line3.split(",")[0])
            train_accuracies[k].append(acc)

    for test_file in test_files:
        with open(test_file) as file:
            lines = file.readlines()

            line1 = lines[0]
            line3 = lines[2]

            k = int(line1.split(",")[1][len(cspa_clusterer):])
            acc = float(line3.split(",")[0])
            test_accuracies[k].append(acc)

    # Compute the average accuracy across different values of L.
    train_avg_accuracies = {k: sum(v) / len(v) for k, v in train_accuracies.items()}
    test_avg_accuracies = {k: sum(v) / len(v) for k, v in test_accuracies.items()}

    return train_avg_accuracies, test_avg_accuracies


def cspa_davies_bouldin(results_path, cspa_clusterer, K_values, datasets):
    """
    This method gets the average davies bouldin score of the CSPA method across all datasets and returns them for
    multiple values of L.

    :param results_path: path of the results to read form.
    :param cspa_clusterer: which clusterer performed the final clustering. Should be METIS or K-Means.
    :param L_values: values of L to get the davies bouldin score from.
    :param datasets: list of datasets to get the accuracy from.
    :return: dictionary of average accuracies for the different values in L_values. Returns two dictionaries: one for
        the test set and one for the train set.
    """
    # Get the files.
    test_files = []
    train_files = []
    for dataset in datasets:
        for k in K_values:
            test_files.append(f"{results_path}/cspa/{cspa_clusterer}{k}/Predictions/{dataset}/testResample0.csv")
            train_files.append(f"{results_path}/cspa/{cspa_clusterer}{k}/Predictions/{dataset}/trainResample0.csv")

    train_davies_bouldin = {k: [] for k in K_values}
    test_davies_bouldin = {k: [] for k in K_values}

    # Get the davies-bouldin scores.
    for train_file in train_files:
        preds = []
        with open(train_file) as file:
            lines = file.readlines()
            line1 = lines[0]
            line2 = lines[1]

            k = int(line1.split(",")[1][len(cspa_clusterer):])
            davies_bouldin = float(line2.split(";")[0])

        train_davies_bouldin[k].append(davies_bouldin)

    for test_file in test_files:
        preds = []
        with open(test_file) as file:
            lines = file.readlines()
            line1 = lines[0]
            line2 = lines[1]

            k = int(line1.split(",")[1][len(cspa_clusterer):])
            davies_bouldin = float(line2.split(";")[0])

        test_davies_bouldin[k].append(davies_bouldin)

    # Compute the average across different values of L.
    train_avg_davies_bouldin = {k: sum(v) / len(v) for k, v in train_davies_bouldin.items()}
    test_avg_davies_bouldin = {k: sum(v) / len(v) for k, v in test_davies_bouldin.items()}

    return train_avg_davies_bouldin, test_avg_davies_bouldin


def plot_cspa_measures(accuracies1, accuracies2, cspa_clusterer1, cspa_clusterer2, title, ylab):
    """
    This method creates a plot for the accuracies of the cspa methods for a different number of clusterers included.

    :param accuracies1: dictionary with as key the value of L and as value the average accuracy for the first CSPA
        method.
    :param accuracies2:  dictionary with as key the value of L and as value the average accuracy for the second CSPA
        method.
    :param cspa_clusterer1: Name of the first clusterer that corresponds to accuracies1.
    :param cspa_clusterer2: Name of the second clusterer that corresponds to accuracies2.
    :param title: title of the plot.
    :param ylab: title on the y-axis
    :return: None.
    """
    # Create the line plot
    plt.plot(accuracies1.keys(), accuracies1.values(), label=cspa_clusterer1, marker='o', linestyle='dotted',
             linewidth=3, color='deepskyblue')
    plt.plot(accuracies2.keys(), accuracies2.values(), label=cspa_clusterer2, marker='o', linestyle='dashed',
             linewidth=3, color='orange')

    # Customize the plot
    plt.xlabel("Number of included clusterings (L)")
    plt.ylabel(ylab)
    plt.grid(True)
    plt.legend()

    # Display the plot
    plt.title(title)
    plt.show()


def ensemble_vs_individual(results_path, figures_path, init_alg_clusterers, datasets, eval_name):
    """
    This method creates the figures for the ensemble methods against individual clusterers. The ensemble methods included
    are equal-SAVM, weighted-SAVM, selective-equal-SAVM, selective-weighted-SAVM, METIS-CSPA-50, METIS-CSPA-55,
    METIS-CSPA-60, METIS-K-Means-50, METIS-K-Means-55, METIS-K-Means-60.

    :param results_path: path of the results to read from.
    :param figures_path: path to write the figures to.
    :param init_alg_clusterers: the list of clusterers which should be included in the graph. Should include
        initialisation algorithm prior to the clustering name separated with a "-".
    :param datasets: list of the datasets to write the results for.
    :param eval_name: name of the directory of the figures.
    :return: None.
    """
    # Get the files.
    test_files = []
    train_files = []
    estimator_names = []
    for dataset in datasets:
        for init_alg_clusterer in init_alg_clusterers:
            test_files.append(f"{results_path}/{init_alg_clusterer}/Predictions/{dataset}/testResample0.csv")
            train_files.append(f"{results_path}/{init_alg_clusterer}/Predictions/{dataset}/trainResample0.csv")

            # Construct strings for in figure:
            init_alg = init_alg_clusterer.split("/")[0]
            if init_alg == "k_plus_plus":
                init_alg = "k-means++"
            clusterer_distance = init_alg_clusterer.split("/")[1]
            clusterer = clusterer_distance.split("-")[0]
            distance = clusterer_distance.split("-")[-1].upper()
            if "KMeans" in clusterer:
                clusterer = "k-means"
            else:
                clusterer = "k-medoids"
            estimator_names.append(clusterer + "-" + distance)

        test_files.append(f"{results_path}/savm/random/equal/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/savm/random/equal/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("eq-SAVM")

        test_files.append(f"{results_path}/savm/random/selective_equal/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/savm/random/selective_equal/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("sel-eq-SAVM")

        test_files.append(f"{results_path}/savm/random/weighted/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/savm/random/weighted/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("w-SAVM")

        test_files.append(f"{results_path}/savm/random/selective_weighted/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/savm/random/selective_weighted/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("sel-w-SAVM")

        test_files.append(f"{results_path}/cspa/METIS60/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/METIS60/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("M-CSPA-60")

        test_files.append(f"{results_path}/cspa/METIS55/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/METIS55/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("M-CSPA-55")

        test_files.append(f"{results_path}/cspa/METIS50/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/METIS50/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("M-CSPA-50")

        test_files.append(f"{results_path}/cspa/K-Means60/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/K-Means60/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("k-CSPA-60")

        test_files.append(f"{results_path}/cspa/K-Means55/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/K-Means55/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("k-CSPA-55")

        test_files.append(f"{results_path}/cspa/K-Means50/Predictions/{dataset}/testResample0.csv")
        train_files.append(f"{results_path}/cspa/K-Means50/Predictions/{dataset}/trainResample0.csv")
        estimator_names.append("k-CSPA-50")

    # Construct the path
    if not os.path.exists(figures_path):
        os.makedirs(figures_path)

    # Make the figures.
    evaluate_clusterers_from_file(test_files, figures_path, eval_name=eval_name + "_TEST", estimator_names=estimator_names)
    evaluate_clusterers_from_file(train_files, figures_path, eval_name=eval_name + "_TRAIN", estimator_names=estimator_names)


def cspa_ensembles(results_path, figures_path, L_values, datasets, eval_name, clusterer):
    """
    This method constructs the figures for the CSPA method for different values of L for the train and test set. The
    final clustering algorithm should be provided.

    :param results_path: path of the results to read from.
    :param figures_path: path to write the figures to.
    :param L_values: list of different values of L.
    :param datasets: list of the used datasets.
    :param eval_name: name of the evaluation.
    :param clusterer: name of the final clusterer of the CSPA algorithm.
    :return: None.
    """

    # Get the files.
    test_files = []
    train_files = []
    estimator_names = []
    for dataset in datasets:
        for l in L_values:
            test_files.append(f"{results_path}/cspa/{clusterer}{l}/Predictions/{dataset}/testResample0.csv")
            train_files.append(f"{results_path}/cspa/{clusterer}{l}/Predictions/{dataset}/trainResample0.csv")
            estimator_names.append(f"CSPA-{l}")

    # Make the directory.
    if not os.path.exists(figures_path):
        os.makedirs(figures_path)

    # Construct the figures.
    evaluate_clusterers_from_file(test_files, figures_path, eval_name=eval_name + "_TEST", estimator_names=estimator_names)
    evaluate_clusterers_from_file(train_files, figures_path, eval_name=eval_name + "_TRAIN", estimator_names=estimator_names)


def construct_coassociation_matrices(clusterings):
    """
    This method construct the coassociation matrix for the example of the methodology.

    :param clusterings: the label vectors of the clusterings of the data in a double list.
    :return: the coassociation matrix.
    """
    n_cases = len(clusterings[0])

    # Construct coassociation matrix:
    coassoc_matrix = np.zeros((n_cases, n_cases), dtype=int)

    for labels in clusterings:
        for i in range(n_cases):
            for j in range(n_cases):
                if labels[i] == labels[j]:
                    coassoc_matrix[i, j] += 1

    return coassoc_matrix / len(clusterings)


def plot_graph(coassoc_matrix):
    """
    Plots the graph representation of a coassociation matrix.

    :param coassoc_matrix: the coassociation matrix to plot the graph for.
    :return: None
    """
    # Initialise variables.
    G = nx.Graph()
    n_cases = coassoc_matrix.shape[0]
    nodes = list(range(1, n_cases + 1))
    G.add_nodes_from(nodes)

    # Add weighted edges
    for i in range(1, n_cases + 1):
        for j in range(1, n_cases + 1):
            if coassoc_matrix[i-1, j-1] > 0 and i != j:
                G.add_edge(i, j, weight=float(coassoc_matrix[i-1, j-1]))

    # Draw graph with the weights on the edges.
    labels = nx.get_edge_attributes(G, 'weight')
    pos = nx.spring_layout(G, seed=1)
    plt.figure(1)
    nx.draw_networkx(G, pos, with_labels=True, linewidths=2, width=2, node_size=700, font_size=18, font_weight='bold',
                     node_color="skyblue", edgecolors="black", margins=0.05)
    nx.draw_networkx_edge_labels(G, pos, edge_labels=labels, font_weight='bold', rotate=False, font_size=14)
    plt.box(False)

    # Remove edges and Draw graph with the minimal cut into three parts.
    G.remove_edges_from([(2, 5), (2, 4), (3, 5), (6, 5)])
    plt.figure(2)
    nx.draw_networkx(G, pos, with_labels=True, linewidths=2, width=2, node_size=700, font_size=18, font_weight='bold',
                     node_color="skyblue", edgecolors="black", margins=0.05)
    plt.box(False)
    plt.show()


def table_accuracies(results_path, tables_path, clusterers, datasets, init_algorithms):
    """
    This method constructs a file for the table of the accuracy for the different clusteres and initialisation
    algorithms.

    :param results_path: path to read the results from.
    :param tables_path: path to write the table to.
    :param clusterers: the clusterers to construct the table for.
    :param datasets: the datasets to include in the analysis.
    :param init_algorithms: the different initialisation algorithms for the clusterers.
    :return: None.
    """

    # Get the files.
    test_files = []
    train_files = []
    for dataset in datasets:
        for clusterer in clusterers:
            for init_algorithm in init_algorithms:
                test_files.append(f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/testResample0.csv")
                train_files.append(f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/trainResample0.csv")

    train_accuracies = {}
    test_accuracies = {}

    # Get the accuracies for the train set.
    for train_file in train_files:
        path = train_file.split("/")

        dataset = path[-2]
        clusterer = path[-4]
        init_algorithm = path[-5]

        with open(train_file) as file:
            lines = file.readlines()
            line3 = lines[2]
            acc = 100 * float(line3.split(",")[0])

        key = init_algorithm + "-" + clusterer
        if key in train_accuracies.keys():
            train_accuracies[key].append(acc)
        else:
            train_accuracies[key] = [acc]

    # Get the accuracies for the test set.
    for test_file in test_files:
        path = test_file.split("/")

        dataset = path[-2]
        clusterer = path[-4]
        init_algorithm = path[-5]

        with open(test_file) as file:
            lines = file.readlines()
            line3 = lines[2]
            acc = 100 * float(line3.split(",")[0])

        key = init_algorithm + "-" + clusterer
        if key in test_accuracies.keys():
            test_accuracies[key].append(acc)
        else:
            test_accuracies[key] = [acc]

    # Take average
    train_average_accuracies = {key: sum(acc) / len(acc) for key, acc in train_accuracies.items()}
    test_average_accuracies = {key: sum(acc) / len(acc) for key, acc in test_accuracies.items()}

    train_df_accuracies = {}
    test_df_accuracies = {}

    # Construct the dataframe in the right format for easy copy and pasting into Overleaf.
    for key, acc in train_average_accuracies.items():
        key_split = key.split("-")
        distance = key_split[-1]
        clusterer = key_split[-2] + "-" + key_split[-3]

        if clusterer in train_df_accuracies.keys():
            train_df_accuracies[clusterer][distance] = acc
        else:
            train_df_accuracies[clusterer] = {distance: acc}

    for key, acc in test_average_accuracies.items():
        key_split = key.split("-")
        distance = key_split[-1]
        clusterer = key_split[-2] + "-" + key_split[-3]

        if clusterer in test_df_accuracies.keys():
            test_df_accuracies[clusterer][distance] = acc
        else:
            test_df_accuracies[clusterer] = {distance: acc}

    train_df = pd.DataFrame(train_df_accuracies)
    test_df = pd.DataFrame(test_df_accuracies)

    train_df.loc['Average'] = train_df.mean(numeric_only=True, axis=0)
    test_df.loc['Average'] = test_df.mean(numeric_only=True, axis=0)

    train_df = train_df.round(2)
    test_df = test_df.round(2)

    # Make the directory
    if not os.path.exists(tables_path):
        os.makedirs(tables_path)

    # Write the final results
    train_df.to_csv(tables_path + "/acc_table_TRAIN.csv", sep="&")
    test_df.to_csv(tables_path + "/acc_table_TEST.csv", sep="&")


def table_run_times(results_path, tables_path, clusterers, datasets, init_algorithms):
    """
    This method constructs a file for the tables of the run times for the different clusteres and initialisation
    algorithms.

    :param results_path: path to read the results from.
    :param tables_path: path to write the table to.
    :param clusterers: the clusterers to construct the table for.
    :param datasets: the datasets to include in the analysis.
    :param init_algorithms: the different initialisation algorithms for the clusterers.
    :return: None.
    """

    # Get the files.
    train_files = []
    test_files = []
    for dataset in datasets:
        for clusterer in clusterers:
            for init_algorithm in init_algorithms:
                train_files.append(f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/trainResample0.csv")
                test_files.append(f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/testResample0.csv")

    # Initialise dictionaries for the fit times and the predict times in the train and test set.
    fit_times_distances = {}
    fit_times_clusterers = {}
    fit_times_init_algorithms = {}

    train_predict_times_distances = {}
    train_predict_times_clusterers = {}
    train_predict_times_init_algorithms = {}

    test_predict_times_distances = {}
    test_predict_times_clusterers = {}
    test_predict_times_init_algorithms = {}

    # Get the data for the dictionaries for the train set.
    for results_file in train_files:
        path = results_file.split("/")

        dataset = path[-2]
        init_algorithm = path[-5]
        clusterer = path[-4].split('-')[0]
        distance = path[-4].split('-')[1]

        with open(results_file) as file:
            lines = file.readlines()
            line3 = lines[2]
            fit_time = float(line3.split(",")[1])
            predict_time = float(line3.split(",")[2])

        if distance in fit_times_distances.keys():
            fit_times_distances[distance].append(fit_time)
        else:
            fit_times_distances[distance] = [fit_time]

        if clusterer in fit_times_clusterers.keys():
            fit_times_clusterers[clusterer].append(fit_time)
        else:
            fit_times_clusterers[clusterer] = [fit_time]

        if init_algorithm in fit_times_init_algorithms.keys():
            fit_times_init_algorithms[init_algorithm].append(fit_time)
        else:
            fit_times_init_algorithms[init_algorithm] = [fit_time]

        if distance in train_predict_times_distances.keys():
            train_predict_times_distances[distance].append(predict_time)
        else:
            train_predict_times_distances[distance] = [predict_time]

        if clusterer in train_predict_times_clusterers.keys():
            train_predict_times_clusterers[clusterer].append(predict_time)
        else:
            train_predict_times_clusterers[clusterer] = [predict_time]

        if init_algorithm in train_predict_times_init_algorithms.keys():
            train_predict_times_init_algorithms[init_algorithm].append(predict_time)
        else:
            train_predict_times_init_algorithms[init_algorithm] = [predict_time]

    # Get the data for the dictionaries for the test set.
    for results_file in test_files:
        path = results_file.split("/")

        dataset = path[-2]
        init_algorithm = path[-5]
        clusterer = path[-4].split('-')[0]
        distance = path[-4].split('-')[1]

        with open(results_file) as file:
            lines = file.readlines()
            line3 = lines[2]
            predict_time = float(line3.split(",")[2])

        if distance in test_predict_times_distances.keys():
            test_predict_times_distances[distance].append(predict_time)
        else:
            test_predict_times_distances[distance] = [predict_time]

        if clusterer in test_predict_times_clusterers.keys():
            test_predict_times_clusterers[clusterer].append(predict_time)
        else:
            test_predict_times_clusterers[clusterer] = [predict_time]

        if init_algorithm in test_predict_times_init_algorithms.keys():
            test_predict_times_init_algorithms[init_algorithm].append(predict_time)
        else:
            test_predict_times_init_algorithms[init_algorithm] = [predict_time]

    # Take the average for all the dictionaries.
    avg_fit_times_distances = {key: sum(value) for key, value in fit_times_distances.items()}
    avg_fit_times_clusterers = {key: sum(value) for key, value in fit_times_clusterers.items()}
    avg_fit_times_init_algorithms = {key: sum(value) for key, value in fit_times_init_algorithms.items()}

    avg_train_predict_times_distances = {key: sum(value) for key, value in train_predict_times_distances.items()}
    avg_train_predict_times_clusterers = {key: sum(value) for key, value in train_predict_times_clusterers.items()}
    avg_train_predict_times_init_algorithms = {key: sum(value) for key, value in train_predict_times_init_algorithms.items()}

    avg_test_predict_times_distances = {key: sum(value) for key, value in test_predict_times_distances.items()}
    avg_test_predict_times_clusterers = {key: sum(value) for key, value in test_predict_times_clusterers.items()}
    avg_test_predict_times_init_algorithms = {key: sum(value) for key, value in test_predict_times_init_algorithms.items()}

    # Construct dataframes for the final tables.
    distances_df = pd.DataFrame({"Fit time": avg_fit_times_distances, "Predict time (train set)": avg_train_predict_times_distances, "Predict time (test set)": avg_test_predict_times_distances}) / 3600 / 1000
    clusterers_df = pd.DataFrame({"Fit time": avg_fit_times_clusterers, "Predict time (train set)": avg_train_predict_times_clusterers, "Predict time (test set)": avg_test_predict_times_clusterers}) / 3600 / 1000
    init_algorithms_df = pd.DataFrame({"Fit time": avg_fit_times_init_algorithms, "Predict time (train set)": avg_train_predict_times_init_algorithms, "Predict time (test set)": avg_test_predict_times_init_algorithms}) / 3600 / 1000

    distances_df.loc['Total'] = distances_df.sum(numeric_only=True, axis=0)

    # Write the final tables to a file.
    distances_df.round(2).to_csv(tables_path + "/fit_times_table_distances.csv", sep="&")
    clusterers_df.round(2).to_csv(tables_path + "/fit_times_table_clusterers.csv", sep="&")
    init_algorithms_df.round(2).to_csv(tables_path + "/fit_times_table_init_algorithms.csv", sep="&")


# Construct the table for the run times.
table_run_times(RESULTS_PATH, TABLES_PATH, CLUSTERERS, DATASETS, INIT_ALGORITHMS)

# Construct the figure for the coassociation graph for CSPA.
coassoc_matrix = construct_coassociation_matrices([[1, 1, 2, 2, 3, 3], [3, 1, 2, 2, 1, 3], [1, 1, 2, 2, 3, 1], [1, 2, 3, 2, 3, 1]])
print(coassoc_matrix)
plot_graph(coassoc_matrix)

# Get the table of accuracies for both the test and train set.
table_accuracies(RESULTS_PATH, TABLES_PATH, CLUSTERERS, DATASETS, INIT_ALGORITHMS)


kmeans_clusterers = [clusterer for clusterer in CLUSTERERS if "KMeans" in clusterer]
kmedoids_clusterers = [clusterer for clusterer in CLUSTERERS if "KMedoids" in clusterer]

# Construct the result files for random KMeans and KMedoids.
single_init_algorithm(RESULTS_PATH + "/random", FIGURES_PATH + "/random", kmeans_clusterers, DATASETS, 'KMeans')
single_init_algorithm(RESULTS_PATH + "/random", FIGURES_PATH + "/random", kmedoids_clusterers, DATASETS, 'KMedoids')

# Construct the result files for forgy KMeans and KMedoids.
single_init_algorithm(RESULTS_PATH + "/forgy", FIGURES_PATH + "/forgy", kmeans_clusterers, DATASETS, 'KMeans')
single_init_algorithm(RESULTS_PATH + "/forgy", FIGURES_PATH + "/forgy", kmedoids_clusterers, DATASETS, 'KMedoids')

# Construct the result files for kmeans++/kmedoids++ KMeans and KMedoids.
single_init_algorithm(RESULTS_PATH + "/k_plus_plus", FIGURES_PATH + "/k_plus_plus", kmeans_clusterers, DATASETS, 'KMeans')
single_init_algorithm(RESULTS_PATH + "/k_plus_plus", FIGURES_PATH + "/k_plus_plus", kmedoids_clusterers, DATASETS, 'KMedoids')

# Construct the result files for kmeans against kmedoids.
selected_clusterers_k_plus_plus = [
    "k_plus_plus/KMeans-ed",
    "k_plus_plus/KMeans-erp",
    "k_plus_plus/KMeans-msm",
    "k_plus_plus/KMeans-lcss",
    "k_plus_plus/KMeans-edr",
    "k_plus_plus/KMedoids-ed",
    "k_plus_plus/KMedoids-erp",
    "k_plus_plus/KMedoids-msm",
    "k_plus_plus/KMedoids-lcss",
    "k_plus_plus/KMedoids-edr",
]

selected_clusterers_forgy = [
    "forgy/KMeans-ed",
    "forgy/KMeans-erp",
    "forgy/KMeans-msm",
    "forgy/KMeans-lcss",
    "forgy/KMeans-edr",
    "forgy/KMedoids-ed",
    "forgy/KMedoids-erp",
    "forgy/KMedoids-msm",
    "forgy/KMedoids-lcss",
    "forgy/KMedoids-edr",
]
kmeans_vs_kmedoids(RESULTS_PATH, FIGURES_PATH + "/kmeans_vs_kmedoids", selected_clusterers_k_plus_plus, DATASETS, 'k_plus_plus')
kmeans_vs_kmedoids(RESULTS_PATH, FIGURES_PATH + "/kmeans_vs_kmedoids", selected_clusterers_forgy, DATASETS, 'forgy')

# Construct the result files for ensembles methods against top clusterers.
top_clusterers = [
    "k_plus_plus/KMeans-erp",
    "k_plus_plus/KMeans-msm",
    "k_plus_plus/KMedoids-erp",
    "k_plus_plus/KMedoids-msm"
]
ensemble_vs_individual(RESULTS_PATH, FIGURES_PATH + "/ensembles_vs_individual", top_clusterers, DATASETS, 'ensembles_vs_individual')

cspa_ensembles(RESULTS_PATH, FIGURES_PATH + "/cspa_comparison", L_VALUES, DATASETS, 'METIS', 'METIS')
cspa_ensembles(RESULTS_PATH, FIGURES_PATH + "/cspa_comparison", L_VALUES, DATASETS, 'K-Means', 'K-Means')

top_clusterers = [
    "k_plus_plus/KMedoids-erp",
    "k_plus_plus/KMedoids-msm"
]
ensemble_vs_individual(RESULTS_PATH, FIGURES_PATH + "/ensembles_vs_individual", top_clusterers, DATASETS, 'ensembles_vs_individual')

train_acc_metis_cspa, test_acc_metis_cspa = cspa_accuracies(RESULTS_PATH, "METIS", L_VALUES, DATASETS)
train_acc_kmeans_cspa, test_acc_kmeans_cspa = cspa_accuracies(RESULTS_PATH, "K-Means", L_VALUES, DATASETS)

plot_cspa_measures(train_acc_metis_cspa, train_acc_kmeans_cspa, cspa_clusterer1="METIS", cspa_clusterer2="K-Means", title="Average accuracy on the train set for CSPA", ylab="Accuracy")
plot_cspa_measures(test_acc_metis_cspa, test_acc_kmeans_cspa, cspa_clusterer1="METIS", cspa_clusterer2="K-Means", title="Average accuracy on the test set for CSPA", ylab="Accuracy")

train_db_metis_cspa, test_db_metis_cspa = cspa_davies_bouldin(RESULTS_PATH, "METIS", L_VALUES, DATASETS)
train_db_kmeans_cspa, test_db_kmeans_cspa = cspa_davies_bouldin(RESULTS_PATH, "K-Means", L_VALUES, DATASETS)

plot_cspa_measures(train_db_metis_cspa, train_db_kmeans_cspa, cspa_clusterer1="METIS", cspa_clusterer2="K-Means", title="Average Davies-Boulding Index (DBI) on the train set for CSPA", ylab="DBI")
plot_cspa_measures(test_db_metis_cspa, test_db_kmeans_cspa, cspa_clusterer1="METIS", cspa_clusterer2="K-Means", title="Average Davies-Boulding Index (DBI) on the test set for CSPA", ylab="DBI")
