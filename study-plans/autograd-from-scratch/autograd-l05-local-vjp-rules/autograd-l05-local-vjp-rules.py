def local_vjp(operation: str, inputs: list, output: float, upstream_gradient: float) -> list:
    """
    Returns a list of float gradient contributions in input order.
    """
    if operation == "add":
        return [upstream_gradient, upstream_gradient]

    if operation == "mul":
        gb = upstream_gradient * inputs[1]
        ga = upstream_gradient * inputs[0]
        return gb, ga
    return [(1 - output * output) * upstream_gradient]
    