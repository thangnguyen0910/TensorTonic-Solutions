import torch

def compute_gradient(values: torch.Tensor) -> torch.Tensor:
    """
    Returns a float32 gradient tensor with the same shape as values.
    """
    x = values.detach().clone().requires_grad_(True)
    y = (x ** 3 + 2 * x).sum()
    y.backward()
    return x.grad
