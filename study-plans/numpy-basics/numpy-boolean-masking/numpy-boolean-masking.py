import numpy as np

def row_summary(data: list, threshold: float) -> np.ndarray:
    """
    Returns a float64 array of shape (3, m, n): mask, any-row, all-row.
    """
    data = np.asarray(data, dtype = np.float64)
    mask = np.where(data > threshold, 1, 0)
    any = np.where((data > threshold).any(axis = 1, keepdims = True), data, 0)
    all = np.where((data > threshold).all(axis = 1, keepdims = True), data, 0)
    

    return np.stack([mask, any, all])
    
