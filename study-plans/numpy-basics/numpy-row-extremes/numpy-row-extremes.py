import numpy as np

def row_extremes(data: list) -> np.ndarray:
    """
    Returns float64 rows of maxima, maximum indices, minima, and minimum indices.
    """
    data = np.asarray(data, dtype = np.float64)
    max_vals = np.max(data, axis = 1)
    min_vals = np.min(data, axis = 1)
    idxs_max_vals = np.argmax(data, axis = 1)
    idxs_min_vals = np.argmin(data, axis = 1)

    return np.stack([max_vals, idxs_max_vals, min_vals, idxs_min_vals])
