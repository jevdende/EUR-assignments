"""This file performs the performance analysis across different types of datasets for the clustering methods.

@author 622894je Jesse van der Ende
"""

import os

import pandas as pd
from clustering_utils import DATASETS, DATA_SUMMARY_PATH, RESULTS_PATH, TABLES_PATH, CLUSTERERS


def data_characteristics(datasets, data_summary_path):
    """
    This method divides the datasets into the groups for different characteristics of the data. Returns a dictionary
    which has as keys the characteristic the data is split on and as value a dictionary containing the different groups.

    :param datasets: the datasets to include in the analysis.
    :param data_summary_path: the path of the data summary file such that we can divide the data.
    :return: a dictionary which has as keys the characteristic the data is split on and as value a dictionary
        containing the different groups.
    """
    print(datasets)
    print("Total number of selected datasets", len(datasets))
    data_summary = pd.read_csv(data_summary_path)
    print("Unique types of datasets:", pd.unique(data_summary['Type']))
    data_summary = data_summary[data_summary['Name'].isin(datasets)]

    # Convert to numeric
    data_summary['Length'] = pd.to_numeric(data_summary['Length'])

    # Split in groups based on dataset type.
    type_A = data_summary[data_summary['Type'] == 'Image']
    type_B = data_summary[data_summary['Type'] == 'Sensor']
    type_C = data_summary[data_summary['Type'] == 'Simulated']
    type_D = data_summary[data_summary['Type'] == 'Spectro']
    type_E = data_summary[data_summary['Type'] == 'Motion']
    type_part_names = {'A': type_A['Name'].tolist(), 'B': type_B['Name'].tolist(), 'C': type_C['Name'].tolist(), 'D': type_D['Name'].tolist(), 'E': type_E['Name'].tolist()}

    # Split in groups based on number of classes.
    clusters_A = data_summary[(data_summary['Class'] == 2) | (data_summary['Class'] == 3)]
    clusters_B = data_summary[(data_summary['Class'] == 4) | (data_summary['Class'] == 5)]
    clusters_C = data_summary[data_summary['Class'] >= 6]
    clusters_part_names = {'A': clusters_A['Name'].tolist(), 'B': clusters_B['Name'].tolist(), 'C': clusters_C['Name'].tolist()}

    # Split in groups based on number of train instances.
    cases_A = data_summary[data_summary['Train '] <= 100]
    cases_B = data_summary[(100 < data_summary['Train ']) & (data_summary['Train '] <= 200)]
    cases_C = data_summary[data_summary['Train '] > 200]
    cases_part_names = {'A': cases_A['Name'].tolist(), 'B': cases_B['Name'].tolist(), 'C': cases_C['Name'].tolist()}

    # Split in groups based on length on the times series.
    length_A = data_summary[data_summary['Length'] <= 200]
    length_B = data_summary[(200 < data_summary['Length']) & (data_summary['Length'] <= 450)]
    length_C = data_summary[data_summary['Length'] > 450]
    length_part_names = {'A': length_A['Name'].tolist(), 'B': length_B['Name'].tolist(), 'C': length_C['Name'].tolist()}

    return {'Type': type_part_names, 'Clusters': clusters_part_names, 'Cases': cases_part_names, 'Length': length_part_names}


def accuracies_table(results_path, partitions, clusterers, init_algorithm, tables_path):
    """
    This method constructs the table for the average accuracies across the different groups based on characteristics of
    the data.

    :param results_path: path to read the results from.
    :param partitions: dictionary containing multiple partitions of the datasets.
    :param clusterers: clusterers to include in the analysis.
    :param init_algorithm: initialisation algorithm for which to perform the analysis.
    :param tables_path: path to write the table to.
    :return: None.
    """

    # Initialise dictionaries.
    train_dict = {clusterer: {} for clusterer in clusterers}
    train_dict["K-means60"] = {}
    train_dict["K-means55"] = {}
    train_dict["K-means50"] = {}
    train_dict["METIS60"] = {}
    train_dict["METIS55"] = {}
    train_dict["METIS50"] = {}

    test_dict = {clusterer: {} for clusterer in clusterers}
    test_dict["K-means60"] = {}
    test_dict["K-means55"] = {}
    test_dict["K-means50"] = {}
    test_dict["METIS60"] = {}
    test_dict["METIS55"] = {}
    test_dict["METIS50"] = {}

    test_dict["equal"] = {}
    test_dict["selective_equal"] = {}
    test_dict["selective_weighted"] = {}
    test_dict["weighted"] = {}
    train_dict["equal"] = {}
    train_dict["selective_equal"] = {}
    train_dict["selective_weighted"] = {}
    train_dict["weighted"] = {}

    # Get the accuracies across different groups of the data
    for split, partition in partitions.items():
        train_accuracies = {clusterer: {split + key: [] for key in partition.keys()} for clusterer in clusterers}
        test_accuracies = {clusterer: {split + key: [] for key in partition.keys()} for clusterer in clusterers}

        train_accuracies["K-means60"] = {split + key: [] for key in partition.keys()}
        train_accuracies["K-means55"] = {split + key: [] for key in partition.keys()}
        train_accuracies["K-means50"] = {split + key: [] for key in partition.keys()}
        test_accuracies["K-means60"] = {split + key: [] for key in partition.keys()}
        test_accuracies["K-means55"] = {split + key: [] for key in partition.keys()}
        test_accuracies["K-means50"] = {split + key: [] for key in partition.keys()}

        train_accuracies["METIS60"] = {split + key: [] for key in partition.keys()}
        train_accuracies["METIS55"] = {split + key: [] for key in partition.keys()}
        train_accuracies["METIS50"] = {split + key: [] for key in partition.keys()}
        test_accuracies["METIS60"] = {split + key: [] for key in partition.keys()}
        test_accuracies["METIS55"] = {split + key: [] for key in partition.keys()}
        test_accuracies["METIS50"] = {split + key: [] for key in partition.keys()}

        train_accuracies["equal"] = {split + key: [] for key in partition.keys()}
        train_accuracies["selective_equal"] = {split + key: [] for key in partition.keys()}
        train_accuracies["selective_weighted"] = {split + key: [] for key in partition.keys()}
        train_accuracies["weighted"] = {split + key: [] for key in partition.keys()}
        test_accuracies["equal"] = {split + key: [] for key in partition.keys()}
        test_accuracies["selective_equal"] = {split + key: [] for key in partition.keys()}
        test_accuracies["selective_weighted"] = {split + key: [] for key in partition.keys()}
        test_accuracies["weighted"] = {split + key: [] for key in partition.keys()}

        # Get the accuracies for the ensemble methods and individual clusterers.
        for key, datasets in partition.items():
            for dataset in datasets:
                # CSPA ensembles:
                for ensemble in ["METIS60", "METIS55", "METIS50", "K-means60", "K-means55", "K-means50"]:

                    test_file = f"{results_path}/cspa/{ensemble}/Predictions/{dataset}/testResample0.csv"
                    train_file = f"{results_path}/cspa/{ensemble}/Predictions/{dataset}/trainResample0.csv"

                    with open(train_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    train_accuracies[ensemble][split + key].append(acc)

                    with open(test_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    test_accuracies[ensemble][split + key].append(acc)

                # SAVM ensembles:
                for ensemble in ["equal", "selective_equal", "selective_weighted", "weighted"]:
                    test_file = f"{results_path}/savm/random/{ensemble}/Predictions/{dataset}/testResample0.csv"
                    train_file = f"{results_path}/savm/random/{ensemble}/Predictions/{dataset}/trainResample0.csv"

                    with open(train_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    train_accuracies[ensemble][split + key].append(acc)

                    with open(test_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    test_accuracies[ensemble][split + key].append(acc)

                # Individual clusterers:
                for clusterer in clusterers:
                    test_file = f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/testResample0.csv"
                    train_file = f"{results_path}/{init_algorithm}/{clusterer}/Predictions/{dataset}/trainResample0.csv"

                    with open(train_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    train_accuracies[clusterer][split + key].append(acc)

                    with open(test_file) as file:
                        lines = file.readlines()
                        line3 = lines[2]
                        acc = 100 * float(line3.split(',')[0])

                    test_accuracies[clusterer][split + key].append(acc)

        # Take average for train and test set.
        train_average_accuracies = {clusterer: {key: sum(acc) / len(acc) for key, acc in accs.items()} for clusterer, accs in train_accuracies.items()}
        test_average_accuracies = {clusterer: {key: sum(acc) / len(acc) for key, acc in accs.items()} for clusterer, accs in test_accuracies.items()}

        # Add the average to one dictionary.
        train_dict = {clusterer: {**dict, **train_average_accuracies[clusterer]} for clusterer, dict in train_dict.items()}
        test_dict = {clusterer: {**dict, **test_average_accuracies[clusterer]} for clusterer, dict in test_dict.items()}

    # Construct dataframe
    train_df = pd.DataFrame(train_dict).transpose()
    test_df = pd.DataFrame(test_dict).transpose()

    train_df = train_df.round(2)
    test_df = test_df.round(2)

    # Make the path to write the table to.
    if not os.path.exists(tables_path):
        os.makedirs(tables_path)
    # Write the table.
    train_df.to_csv(tables_path + "/perf_table_TRAIN.csv", sep="&")
    test_df.to_csv(tables_path + "/perf_table_TEST.csv", sep="&")

# Get the partitioned datasets.
partitioned_datasets = data_characteristics(DATASETS, DATA_SUMMARY_PATH)

# Construct the table.
kmedoids_clusterers = [clusterer for clusterer in CLUSTERERS if "KMedoids" in clusterer]
accuracies_table(RESULTS_PATH, partitioned_datasets,  kmedoids_clusterers, "k_plus_plus", TABLES_PATH + "/perf_analysis")
