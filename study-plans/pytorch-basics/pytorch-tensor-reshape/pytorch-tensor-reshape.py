import torch

def reshape_tensor(x: torch.Tensor, op: str) -> torch.Tensor:
    """
    Returns the reshaped float32 tensor, including a scalar tensor after a complete squeeze.
    """
    if op == "flatten":
        return torch.flatten(x)
    if op == "squeeze":
        return torch.squeeze(x)

    return torch.transpose(x, 0, 1)
