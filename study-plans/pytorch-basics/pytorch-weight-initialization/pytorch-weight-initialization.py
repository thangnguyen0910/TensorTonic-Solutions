import torch

def initialize_weights(fan_in: int, fan_out: int, method: str) -> torch.Tensor:
    """
    Returns a float32 weight tensor with shape (fan_out, fan_in).
    """
    shape = (fan_out, fan_in)
    if method == "xavier_normal":
        return torch.randn(shape) * (2 / (fan_in + fan_out)) ** 0.5 
    if method == "he_normal":
        return torch.randn(shape) * (2 / fan_in) ** 0.5 
        
    
    if method == "xavier_uniform":
        a = (6 / (fan_in + fan_out)) ** 0.5
        return torch.rand(shape) * 2 * a - a  
    if method == "he_uniform":
        a = (6 / fan_in) ** 0.5
        return torch.rand(shape) * 2 * a - a