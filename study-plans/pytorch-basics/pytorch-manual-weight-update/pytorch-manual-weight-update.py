import torch
import torch.nn as nn

def manual_train_step(model: nn.Module, X: torch.Tensor, y: torch.Tensor, criterion: nn.Module, lr: float) -> float:
    """
    Returns the pre-update batch loss as a Python float.
    """
    model.zero_grad() # Clear old gradients
    loss = criterion(model(X), y) # forward pass 
    loss.backward() # compute gradients 

    with torch.no_grad():
        for p in model.parameters():
            if p.grad is not None:
                p -= lr * p.grad

    model.zero_grad()
    return loss.item()