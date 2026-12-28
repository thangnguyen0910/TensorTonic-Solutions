import torch

def activate(x: torch.Tensor, method: str = "relu") -> torch.Tensor:
    """
    Returns a float32 tensor with the same shape as x.
    """
    if method == "relu":
        return torch.maximum(torch.zeros_like(x), x)

    if method == "sigmoid":
        denom = 1 + torch.exp(-x)
        return 1 / denom

    if method == "tanh":
        e = torch.exp(-2 * torch.abs(x))
        return torch.sign(x) * (1 - e) / (1 + e)

    if method == "leaky_relu":
        return torch.where(x > 0, x, 0.01 * x)
