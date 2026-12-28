import numpy as np

def winsorize(data: list, lo_q: float, hi_q: float) -> np.ndarray:
    """
    Returns float64 slices of clipped values, lower mask, and upper mask.
    """
    data = np.asarray(data, dtype = np.float64)
    low = np.percentile(data, lo_q, axis = 0) # return the value below q % data falls 
    high = np.percentile(data, hi_q, axis = 0)

    clipped = np.clip(data, low, high)
    low_mask = data < low
    high_mask = data > high 
    return np.stack([clipped, low_mask, high_mask])
    
