import torch

def softmax(logits: torch.Tensor) -> torch.Tensor:
    """
    Returns a float32 probability tensor with the same shape as logits.
    """
    max_val = torch.max(logits, dim = 1, keepdim = True).values
    scaled_max = torch.exp(logits - max_val)
    total = torch.sum(scaled_max, dim = 1, keepdim = True)

    return scaled_max / total
