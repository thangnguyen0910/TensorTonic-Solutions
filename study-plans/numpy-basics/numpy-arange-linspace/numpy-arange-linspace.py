import numpy as np

def create_sequence(start: float, stop: float, param: float, kind: str) -> np.ndarray:
    """
    Returns a 1D float64 array containing the requested sequence.
    """
    if kind == "arange":
        ans = np.arange(start = start, stop = stop, step = param, dtype=np.float64)
        return ans[ans < stop]
    elif kind == "linspace":
        return np.linspace(start = start, stop = stop, num = param, dtype=np.float64)
