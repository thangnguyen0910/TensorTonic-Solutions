import torch

def compute_loss(pred: torch.Tensor, target: torch.Tensor, method: str, delta: float = 1.0) -> torch.Tensor:
    """
    Returns a scalar float32 loss tensor connected to pred.
    """
    if method == "mse":
        return torch.mean((pred - target) ** 2) 

    if method == "cross_entropy":
        max_val = torch.max(pred, dim = 1, keepdim = True).values
        sum_exp = torch.exp(pred - max_val).sum(dim = 1)
        log_sum_exp = max_val.squeeze(1) + torch.log(sum_exp)
        rows = torch.arange(pred.shape[0], device = pred.device)
        correct_scores = pred[rows, target]
        return (log_sum_exp - correct_scores).mean()

    a = pred - target 
    loss = torch.where(torch.abs(a) <= delta, 0.5 * a * a, delta * (torch.abs(a) - 0.5 * delta))
    return torch.mean(loss)
        
