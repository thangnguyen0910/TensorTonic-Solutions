import numpy as np

def norm_gate(X: list, W: list, threshold: float) -> np.ndarray:
    """
    Returns an (n, k) float64 matrix of norm-gated transformed rows.
    """
    X = np.asarray(X, dtype = np.float64)
    W = np.asarray(W, dtype = np.float64)

    Z = X @ W 
    Y = np.where(np.linalg.norm(Z, axis = 1, keepdims = True) >= threshold, Z, 0)
    return Y