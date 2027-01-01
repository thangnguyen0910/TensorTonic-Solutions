import math

def warmup_cosine_schedule(base_lr: float, warmup_steps: int, total_steps: int) -> list[float]:
    """
    Returns one Python float learning rate per step.
    """
    learning_rates = []
    cur_lr = base_lr
    for i in range (warmup_steps):
        cur_lr = base_lr * (i + 1) / warmup_steps
        learning_rates.append(cur_lr)
    for i in range (warmup_steps, total_steps):
        cur_lr = (base_lr / 2) * (1 + math.cos(math.pi * (i - warmup_steps) / (total_steps - warmup_steps)))
        learning_rates.append(cur_lr)
    return learning_rates
