import numpy as np

def tile_diff(data: list, reps: int) -> np.ndarray:
    """
    Returns float64 slices of tiled values and next-row differences with a final zero row.
    """
    x = np.asarray(data, dtype = np.float64) # (m, n)
    T = np.tile(x, (reps, 1))

    D = np.zeros_like(T)
    D[:-1] = T[1:] - T[:-1]
    return np.stack([T, D])
    
