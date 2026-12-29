import torch

def softmax(logits: torch.Tensor) -> torch.Tensor:
    """
    Returns a float32 probability tensor with the same shape as logits.
    """
    max_logits = torch.max(logits, dim = 1, keepdim = True).values
    stable_logits = torch.exp(logits - max_logits)
    total_logits = torch.sum(stable_logits, dim = 1, keepdim = True)

    return stable_logits / total_logits