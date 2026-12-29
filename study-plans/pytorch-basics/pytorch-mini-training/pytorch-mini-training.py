import torch
import torch.nn as nn

def train_epoch(model: nn.Module, dataloader: torch.utils.data.DataLoader, criterion: nn.Module, optimizer: torch.optim.Optimizer) -> float:
    """
    Returns the mean batch loss as a Python float.
    """
    total_loss = 0
    model.train() # switch model to training mode
    for X, y in dataloader:
        optimizer.zero_grad() # clear the previous batch's gradients
        loss = criterion(model(X), y) # forward pass and loss 
        loss.backward() # compute gradients
        optimizer.step() # update the parameters

        total_loss += loss.item()

    return total_loss / len(dataloader)
