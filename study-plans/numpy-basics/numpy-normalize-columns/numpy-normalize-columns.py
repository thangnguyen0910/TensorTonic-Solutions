import numpy as np

def normalize(data: list) -> np.ndarray:
    """
    Returns a float64 matrix standardized independently by column.
    """
    mean_cols = np.mean(data, axis = 0, keepdims = True)
    std_cols = np.std(data, axis = 0, keepdims = True)

    return (data - mean_cols) / std_cols
