import numpy as np

def norm_diff(a: list, b: list, lo: float, hi: float) -> np.ndarray:
    """
    Returns a float64 array of absolute normalized differences.
    """
    a = np.asarray(a, dtype = np.float64)
    b = np.asarray(b, dtype = np.float64)

    numerator = np.abs(np.clip(a, lo, hi) - np.clip(b, lo, hi))
    denominator = hi - lo 
    return numerator / denominator
