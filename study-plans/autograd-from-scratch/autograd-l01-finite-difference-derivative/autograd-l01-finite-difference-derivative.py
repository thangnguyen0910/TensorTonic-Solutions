import numpy as np

def f(x: int, coefficients: list[int]):
    ans = 0 
    power = 1
    for k in range (len(coefficients)):
        ans += coefficients[k] * power
        power *= x 

    return ans
    
def finite_difference_derivative(coefficients: list, x: float, h: float) -> tuple[float, float, float]:
    """
    Returns the value at x, the value at x plus h, and the estimated slope.
    """
    val_x_h = f(x + h, coefficients) 
    val_x = f(x, coefficients)
    ans = (val_x_h - val_x) / h
    return (val_x, val_x_h, ans)