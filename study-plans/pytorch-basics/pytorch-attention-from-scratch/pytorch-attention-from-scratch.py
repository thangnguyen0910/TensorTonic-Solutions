import torch

def scaled_dot_product_attention(Q: torch.Tensor, K: torch.Tensor, V: torch.Tensor) -> torch.Tensor:
    """
    Returns a float32 attention tensor of shape (batch, seq_q, d_v).
    """
    scores = torch.matmul(Q, K.transpose(-2, -1))
    d_k = K.shape[-1]
    output = torch.softmax(scores / (d_k ** 0.5), dim = -1) @ V 

    return output
