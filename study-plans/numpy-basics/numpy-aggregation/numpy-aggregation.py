import numpy as np

def summarize(data: list, axis: int) -> np.ndarray:
    """
    Returns float64 rows of mean, standard deviation, minimum, and maximum.
    """
    data = np.asarray(data, dtype = np.float64)
    mean_data = np.mean(data, axis = axis)
    std_data = np.std(data, axis = axis)
    min_data = np.min(data, axis = axis)
    max_data = np.max(data, axis = axis)

    return np.stack([mean_data, std_data, min_data, max_data])
