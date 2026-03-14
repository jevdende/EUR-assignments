"""This clas contains some utils for the clustering algorithms. It contains global variables that are useful for all
the used algorithms, as well as a method that selects the right parameters for the elastic distances to prevent errors.

@author 622894je Jesse van der Ende
"""

__author__ = ["JesseVanDerEnde"]

# Datasets that are used in the thesis:
DATASETS = ['ArrowHead', 'BME', 'Beef', 'BeetleFly', 'BirdChicken', 'CBF', 'Car', 'Chinatown', 'Coffee',
            'DiatomSizeReduction', 'DistalPhalanxOutlineAgeGroup', 'DistalPhalanxTW', 'ECG200', 'ECGFiveDays',
            'FaceFour', 'Fish', 'FreezerRegularTrain', 'FreezerSmallTrain', 'GunPoint', 'GunPointAgeSpan',
            'GunPointMaleVersusFemale', 'GunPointOldVersusYoung', 'Ham', 'Herring', 'InsectEPGRegularTrain',
            'InsectEPGSmallTrain', 'ItalyPowerDemand', 'Lightning2', 'Lightning7', 'Mallat', 'Meat', 'MedicalImages',
            'MiddlePhalanxOutlineAgeGroup', 'MiddlePhalanxTW', 'MoteStrain', 'OliveOil', 'Plane', 'PowerCons',
            'ProximalPhalanxOutlineAgeGroup', 'ProximalPhalanxOutlineCorrect', 'ProximalPhalanxTW',
            'Rock',  'ShapeletSim', 'SmoothSubspace', 'SonyAIBORobotSurface1', 'SonyAIBORobotSurface2', 'Symbols',
            'SyntheticControl', 'ToeSegmentation1', 'ToeSegmentation2', 'Trace', 'TwoLeadECG', 'UMD', 'Wine', 'Yoga']

# Clusterers that are used in the thesis:
CLUSTERERS = [
    "KMeans-dtw",
    "KMeans-ddtw",
    "KMeans-ed",
    "KMeans-edr",
    "KMeans-erp",
    "KMeans-lcss",
    "KMeans-msm",
    "KMeans-twe",
    "KMeans-wdtw",
    "KMeans-wddtw",
    "KMedoids-dtw",
    "KMedoids-ddtw",
    "KMedoids-ed",
    "KMedoids-edr",
    "KMedoids-erp",
    "KMedoids-lcss",
    "KMedoids-msm",
    "KMedoids-twe",
    "KMedoids-wdtw",
    "KMedoids-wddtw",
]

# Ensemble methods that are used in the thesis:
ENSEMBLE_METHODS = [
    "cspa",
    "savm"
]

# Initialisation algorithms that are used in the thesis:
INIT_ALGORITHMS = [
    "random",
    "forgy",
    "k_plus_plus"
]

# Paths to write/read the files from/to:
RESULTS_PATH = 'C:/Users/jesse/OneDrive/Documents/PyCharmProjects/BachelorThesisV2/Results'
DATA_PATH = 'C:/Users/jesse/OneDrive/Documents/PyCharmProjects/BachelorThesisV2/Univariate_ts'
FIGURES_PATH = 'C:/Users/jesse/OneDrive/Documents/PyCharmProjects/BachelorThesisV2/Figures'
TABLES_PATH = 'C:/Users/jesse/OneDrive/Documents/PyCharmProjects/BachelorThesisV2/Tables'
DATA_SUMMARY_PATH = 'C:/Users/jesse/OneDrive/Documents/PyCharmProjects/BachelorThesisV2/DataSummary.csv'

# Random state and resample id:
RESAMPLE_ID = 0
RANDOM_STATE = 1

# Different number of included clusters to run the ensemble methods for:
L_VALUES = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60]


def get_distance_params(cluster_name, defaults_distance_params):
    """
    This method selects the right parameters for the elastic distances. This is to prevent errors in the clustering
    process where to many parameters are given.

    :param cluster_name: the name of the clusterer
    :param defaults_distance_params: the default values of the parameters.
    :return:
    """
    if "wdtw" in cluster_name or "wddtw" in cluster_name:
        wanted_params = ['window', 'g']
    elif "dtw" in cluster_name or "ddtw" in cluster_name:
        wanted_params = ['window']
    elif "lcss" in cluster_name:
        wanted_params = ['window', 'epsilon']
    elif "erp" in cluster_name:
        wanted_params = ['window', 'g']
    elif "edr" in cluster_name:
        wanted_params = ['window', 'epsilon']
    elif "msm" in cluster_name:
        wanted_params = ['window', 'c']
    elif "twe" in cluster_name:
        wanted_params = ['window', 'nu', 'lmdba']
    else:
        wanted_params = []

    return dict((k, defaults_distance_params[k]) for k in wanted_params if k in defaults_distance_params)
