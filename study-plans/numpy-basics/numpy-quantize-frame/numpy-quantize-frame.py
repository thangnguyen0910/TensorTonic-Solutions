import numpy as np

def quantize_and_frame(data: list, decimals: int, pad_width: int) -> np.ndarray:
    """
    Returns float64 slices of rounded, floored, and ceiling-rounded values with zero borders.
    """
    data = np.asarray(data, dtype = np.float64)
    nearest = np.round(data, decimals)
    ceiled = np.ceil(data)
    floored = np.floor(data)

    stacked = np.stack([nearest, floored, ceiled])
    return np.pad(stacked, ((0, 0), (pad_width, pad_width), (pad_width, pad_width)))
    
