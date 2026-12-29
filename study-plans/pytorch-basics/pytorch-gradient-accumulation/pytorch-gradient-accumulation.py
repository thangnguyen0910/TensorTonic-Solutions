import torch

def gradient_accumulation(w_init: torch.Tensor, micro_batches: list, lr: float, accum_steps: int) -> tuple[torch.Tensor, torch.Tensor]:
    """
    Returns (final_weights, last_mean_gradient) as float32 tensors.
    """
    w = w_init.detach().clone().requires_grad_(True)
    mean_grad = torch.zeros_like(w_init, dtype = torch.float32)

    for start in range (0, len(micro_batches), accum_steps):
        group = micro_batches[start: start + accum_steps]
        w.grad = None 
        for (input, target) in group:
            loss = (w @ input - target) ** 2 
            loss.backward()
        mean_grad = w.grad / len(group)
        with torch.no_grad():
            w -= lr * mean_grad 
    return w.detach(), mean_grad
