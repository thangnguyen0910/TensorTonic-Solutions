import torch

def batch_norm(X: torch.Tensor, gamma: torch.Tensor, beta: torch.Tensor, eps: float = 1e-5) -> torch.Tensor:
    """
    Returns a float32 tensor with the same shape as X.
    """
    N, D = X.shape 

    means = torch.mean(X, axis = 0, keepdim = True)
    variances = torch.mean((X - means) ** 2, axis = 0, keepdim = True)

    Y = ((X - means) / torch.sqrt(variances + eps)) * gamma + beta 
    return Y
