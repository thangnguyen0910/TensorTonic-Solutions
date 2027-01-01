import numpy as np

def compute_loss(a, b,c ,f):
    e = a * b + c 
    return e * f 
def gradient_check_product_chain(
    a: float,
    b: float,
    c: float,
    f: float,
    h: float,
) -> tuple[float, list, list, float]:
    """
    Returns loss, analytic gradients, numerical gradients, and maximum error.
    """
    loss = compute_loss(a, b, c, f)
    e = a * b + c 
    analytic = [f * b, f * a, f, e]
    numericals = [ (compute_loss(a + h, b, c, f) - loss) / h, 
                 (compute_loss(a, b + h, c, f) - loss) / h, 
                 (compute_loss(a, b, c + h, f) - loss) / h, 
                 (compute_loss(a, b, c, f + h) - loss) / h
                 ]
    ans = -np.inf
    for i in range (4):
        ans = max(ans, np.abs(analytic[i] - numericals[i]))

    return loss, analytic, numericals, ans
    
    
    
