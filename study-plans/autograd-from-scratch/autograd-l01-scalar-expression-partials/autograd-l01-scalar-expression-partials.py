def f(a, b, c):
    return a * b + c
def scalar_expression_partials(a: float, b: float, c: float, h: float) -> tuple[float, float, float, float]:
    """
    Returns the expression value and numerical partials for a, b, and c.
    """
    original_value = f(a, b, c)
    partial_a = (f(a + h, b, c) - original_value) / h
    partial_b = (f(a, b + h, c) - original_value) / h
    partial_c = (f(a, b, c + h) - original_value) / h

    return (original_value, partial_a, partial_b, partial_c)