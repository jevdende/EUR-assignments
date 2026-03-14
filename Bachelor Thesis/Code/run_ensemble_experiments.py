"""This class runs the experiments for the CSPA and SAVM ensemble methods. It uses the paths and variables from the
clustering_utils file.

@author 622894je Jesse van der Ende
"""


from cspa import CSPA
from savm import SAVM
import tqdm
from clustering_utils import DATASETS, CLUSTERERS, RESULTS_PATH, FIGURES_PATH, INIT_ALGORITHMS, RANDOM_STATE, RESAMPLE_ID, DATA_PATH, L_VALUES


results_path = RESULTS_PATH
figures_path = FIGURES_PATH

datasets = DATASETS
clusterers = CLUSTERERS

init_algorithms = INIT_ALGORITHMS
seed = RANDOM_STATE
resample_id = RESAMPLE_ID
verbose = False

# Initialise the SAVM ensemble methods
ensemble_equal = SAVM("equal", clusterers, init_algorithms, seed, verbose)
ensemble_weighted = SAVM("weighted", clusterers, init_algorithms, seed, verbose)
ensemble_selective_equal = SAVM("selective_equal", clusterers, init_algorithms, seed, verbose)
ensemble_selective_weighted = SAVM("selective_weighted", clusterers, init_algorithms, seed, verbose)

# Run SAVM methods.
for dataset in tqdm.tqdm(datasets, desc=f"Running SAVM method"):
    ensemble_equal.run_savm(results_path, results_path + "/savm", dataset, "random", resample_id)
    ensemble_weighted.run_savm(results_path, results_path + "/savm", dataset, "random", resample_id)
    ensemble_selective_equal.run_savm(results_path, results_path + "/savm", dataset, "random", resample_id)
    ensemble_selective_weighted.run_savm(results_path, results_path + "/savm", dataset, "random", resample_id)

# Run CPSA using K-means for different number of clusterings included.
for l in L_VALUES:
    for dataset in tqdm.tqdm(datasets, desc=f"Running CSPA K-means method for L={l}"):
        cspa_kmeans_method = CSPA(dataset, clusterers, init_algorithms, results_path, "K-Means", resample_id, seed, l, DATA_PATH)
        cspa_kmeans_method.run_cspa(results_path + "/cspa")

# Run CPSA using METIS for different number of clusterings included.
for l in L_VALUES:
    for dataset in tqdm.tqdm(datasets, desc=f"Running CSPA METIS method for L={l}"):
        cspa_metis_method = CSPA(dataset, clusterers, init_algorithms, results_path, "METIS", resample_id, seed, l, DATA_PATH)
        cspa_metis_method.run_cspa(results_path + "/cspa")

