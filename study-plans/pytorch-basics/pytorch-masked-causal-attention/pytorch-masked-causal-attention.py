import torch

def causal_attention(Q: torch.Tensor, K: torch.Tensor, V: torch.Tensor) -> torch.Tensor:
    """
    Returns a float32 tensor of shape (batch, seq_q, d_v).
    """
    d_k = K.shape[-1]
    scores = Q @ K.transpose(-2, -1) / (d_k ** 0.5)
    seq_q, seq_k = scores.shape[-2], scores.shape[-1]
    mask = torch.triu(
        torch.full((seq_q, seq_k), float("-inf"), device=scores.device, dtype=scores.dtype),
        diagonal=1,
    )
    scores += mask
    weights = torch.softmax(scores, dim = -1)
    return weights @ V
