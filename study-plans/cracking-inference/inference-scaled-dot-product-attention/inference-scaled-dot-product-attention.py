import torch

def scaled_dot_product_attention(
    query: torch.Tensor,
    key: torch.Tensor,
    value: torch.Tensor,
    mask = None,
) -> torch.Tensor:
    d_k = key.shape[-1]
    score = torch.matmul(query, key.transpose(-2, -1)) * torch.rsqrt(torch.tensor(d_k))
    if mask is not None:
        if mask.dtype == torch.bool:
            score = score.masked_fill(mask, float("-inf"))
        else:
            score += mask 

    weights = torch.softmax(score, dim = -1)
    return torch.matmul(weights, value) 
