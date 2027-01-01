import torch
import torch.nn as nn

def train_with_scheduler(model: nn.Module, dataloader: torch.utils.data.DataLoader, criterion: nn.Module, optimizer: torch.optim.Optimizer, scheduler: torch.optim.lr_scheduler.StepLR, num_epochs: int) -> dict:
    losses = []
    learning_rates = []
    model.train() # switch the model to training mode
    
    for _ in range (num_epochs):
        learning_rates.append(optimizer.param_groups[0]["lr"])
        batch_losses = []
        for inputs, targets in dataloader:
            optimizer.zero_grad() # only this batch's gradient
            outputs = model(inputs)
            loss = criterion(outputs, targets) # criterion is loss function between output and target
            loss.backward()
            optimizer.step() # actually update the model weights
            batch_losses.append(loss.item())
        losses.append(sum(batch_losses) / len(batch_losses)) 
        scheduler.step() # update the learning rate

    return {"losses": losses, "lrs": learning_rates}
        
