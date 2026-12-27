import numpy as np

def select_by_index(arr: list, indices: list, axis: int) -> np.ndarray:
    """
    Returns a 2D float64 array of the selected rows or columns.
    """
    arr = np.asarray(arr, dtype = np.float64)
    indices = np.asarray(indices, dtype = np.int32)
    return np.take(arr, indices, axis = axis)
