import numpy as np

def corr(x):
    centered = x - np.mean(x, axis = 0, keepdims = True)
    numerator = centered.T @ centered 
    ss = np.sum(centered ** 2, axis = 0)
    denominator = np.sqrt(np.outer(ss, ss))
    return numerator / denominator

def compare_correlations(a: list, b: list) -> np.ndarray:
    """
    Returns float64 correlation matrices for a, b, and their combined rows.
    """
    a = np.asarray(a, dtype = np.float64)
    b = np.asarray(b, dtype = np.float64)

    combined = np.concatenate([a, b], axis = 0)
    return np.stack([corr(a), corr(b), corr(combined)])
