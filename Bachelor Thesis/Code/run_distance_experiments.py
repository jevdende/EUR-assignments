"""This class runs the experiments for the different distance functions. It uses the paths and variables from the
clustering_utils file. The file is obtained from the GitHub page of Holder et al. (2023), and is adjusted to our
needs.

@author 622894je Jesse van der Ende
"""

__author__ = ["MatthewMiddlehurst"]

import os
import sys

os.environ["MKL_NUM_THREADS"] = "1"  # must be done before numpy import!!
os.environ["NUMEXPR_NUM_THREADS"] = "1"  # must be done before numpy import!!
os.environ["OMP_NUM_THREADS"] = "1"  # must be done before numpy import!!

from clustering_utils import get_distance_params
from tsml_eval.publications.y2023.distance_based_clustering.set_distance_clusterer import _set_distance_clusterer
from tsml_eval.experiments.experiments import load_and_run_clustering_experiment
from tsml_eval.utils.experiments import _results_present

from clustering_utils import DATASETS, CLUSTERERS, DATA_PATH, FIGURES_PATH, RESULTS_PATH, RANDOM_STATE, RESAMPLE_ID
import time


def _run_experiment(data_path: str,
                    results_path: str,
                    clusterer_name: str,
                    dataset_name: str,
                    normalise=True,
                    overwrite=False,
                    random_state=1,
                    init_algorithm="random",
                    averaging_method="mean",
                    kmedoids_method="alternate",
                    max_iter=300,
                    n_init=10,
                    resample_id=0,
                    verbose=False
                    ):
    """
    This method runs one experiment for a certain datasets, distance, clustering algorithm and initialisation algorithm.
    The default maximum number of iterations is 300 and the amount of initialisations is 10. Furthermore, the default
    random state is 1 and the default resample id is 0. Data is read from a given path and the results are written in a
    tsml format to results_path.

    Parameters:
    :param data_path: path of the data to read the .ts files from.
    :param results_path: path to write the results to.
    :param clusterer_name: name of the clusterer in the following format: "clustering algorithm"-"distance". Valid
        values for clustering algorithm are k-means or k-medoids. Valid values for the distances are dtw, ddtw, wdtw,
        wddtwd, erp, edr, msm, twe, ed or lcss.
    :param dataset_name: Name of the dataset to run the experiments for.
    :param normalise: Boolean indicating whether to normalise the data.
    :param overwrite: Boolean indicating whether to overwrite the results.
    :param random_state: seed for the random objects.
    :param init_algorithm: initialisation algorithm. Valid values are "random", "forgy" or "kmedoids++"/"kmeans++"
    :param averaging_method: averaging method of the clustering algorithm.
    :param kmedoids_method: method for the kmedoids algorithm. Should be "lloyd" or "pam".
    :param max_iter: maximum number of iterations for the clustering algorithm.
    :param n_init: number of times to initialise the algorithm.
    :param resample_id: resample id for the data.
    :param verbose: Boolean indicating whether to print details about the clustering procedure.
    :return:
    """

    # Construct kwargs for the clustering algorithm.
    kwargs = {"max_iter": max_iter, "n_init": n_init, "init_algorithm": init_algorithm, "verbose": verbose}
    distance = clusterer_name.split("-")[-1]

    default_distance_params = {
        "window": 0.2 if distance == "dtw" or distance == "ddtw" else 1.0,
        "epsilon": 0.05,
        "g": 0.05,
        "c": 1.0,
        "nu": 0.05,
        "lmbda": 1.0
    }

    # Extract the distance parameters used for this particular clusterer.
    kwargs["distance_params"] = get_distance_params(clusterer_name, default_distance_params)

    cnl = clusterer_name.lower()
    if "kmeans" in cnl or "k-means" in cnl:
        kwargs["averaging_method"] = averaging_method
        kwargs["average_params"] = {
            **kwargs["distance_params"],
            "distance": distance,
        }
    else:
        kwargs["method"] = kmedoids_method

    # Skip if not overwrite and results already present.
    if not overwrite and _results_present(
        results_path,
        clusterer_name,
        dataset_name,
        resample_id=resample_id,
        split="BOTH",
    ):
        print("Ignoring, results already present")
    else:
        load_and_run_clustering_experiment(
            data_path,
            results_path,
            dataset_name,
            clusterer=_set_distance_clusterer(clusterer_name, random_state=random_state, **kwargs),
            clusterer_name=clusterer_name,
            row_normalise=normalise,
            n_clusters=-1,
            resample_id=resample_id,
            write_attributes=True,
            build_test_file=True,
            overwrite=overwrite,
        )


#Initialise variables
seed = RANDOM_STATE
resample_id = RESAMPLE_ID
max_iter = 100

overwrite = False
verbose = False

data_path = DATA_PATH
results_path = RESULTS_PATH
figures_path = FIGURES_PATH

datasets = DATASETS
clusterers = CLUSTERERS
kmeans_clusterers = [clusterer for clusterer in clusterers if "KMeans" in clusterer]
kmedoids_clusterers = [clusterer for clusterer in clusterers if "KMedoids" in clusterer]

# Run experiments for all initialisations, clustering algorithms and distances.
for dataset in datasets:
    # Run the random initialised clustering algorithms:
    for clusterer in clusterers:
        start_time = time.time()
        print("random", clusterer, dataset)
        _run_experiment(data_path, results_path + "/random/", clusterer, dataset, random_state=seed,
                        overwrite=overwrite, init_algorithm="random", normalise=True, averaging_method="mean",
                        max_iter=max_iter, verbose=verbose)
        end_time = time.time()
        print("Computation time:", end_time - start_time)

    # Run the kmeans++/kmedoids++ initialised clustering algorithms:
    for clusterer in clusterers:
        if "KMeans" in clusterer:
            init_algorithm = "kmeans++"
        else:
            init_algorithm = "kmedoids++"
        start_time = time.time()
        print(init_algorithm, clusterer, dataset)
        _run_experiment(data_path, results_path + "/k_plus_plus/", clusterer, dataset, random_state=seed,
                        overwrite=overwrite, init_algorithm=init_algorithm, normalise=True, averaging_method="mean",
                        max_iter=max_iter, verbose=verbose)
        end_time = time.time()
        print("Computation time:", end_time - start_time)

    # Run the forgy initialised clustering algorithms:
    for clusterer in clusterers:
        start_time = time.time()
        print("forgy", clusterer, dataset)
        _run_experiment(data_path, results_path + "/forgy/", clusterer, dataset, random_state=seed,
                        overwrite=overwrite, init_algorithm="forgy", normalise=True, averaging_method="mean",
                        max_iter=max_iter, verbose=verbose)
        end_time = time.time()
        print("Computation time:", end_time - start_time)


