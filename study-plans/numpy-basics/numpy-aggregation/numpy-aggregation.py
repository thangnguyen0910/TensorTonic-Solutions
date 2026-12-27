import numpy as np

def summarize(data: list, axis: int) -> np.ndarray:
    """
    Returns float64 rows of mean, standard deviation, minimum, and maximum.
    """
    data = np.asarray(data, dtype=np.float64)
    
    mean_vals = np.mean(data, axis = axis)
    std_vals = np.std(data, axis = axis)
    min_val = np.min(data, axis = axis)
    max_val = np.max(data, axis = axis)
    return np.stack([mean_vals, std_vals, min_val, max_val])
    
