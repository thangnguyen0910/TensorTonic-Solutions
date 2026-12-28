import torch

def calculate_delays(actual_times: torch.Tensor, promised_times: torch.Tensor) -> torch.Tensor:
    """
    Returns one delay in minutes for each order.
    """
    promised_times = promised_times.reshape(-1, 1)
    differences = actual_times - promised_times
    delays = torch.abs(differences)
    return torch.clamp(differences, min = 0)
