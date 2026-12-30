import torch
from torch.utils.data import DataLoader, TensorDataset, WeightedRandomSampler

def create_balanced_loader(features: torch.Tensor, labels: torch.Tensor, batch_size: int) -> DataLoader:
    """
    Returns a DataLoader with inverse-frequency sampling and replacement.
    """
    # Rows from rare classes get a bigger weight, so every class ends up with the same total
    # chance of being drawn
    _, inverse, counts = torch.unique(labels, return_inverse = True, return_counts = True)
    weights = 1 / counts[inverse].double()
    
    sampler = WeightedRandomSampler(weights, num_samples = len(labels), replacement = True)
    dataset = TensorDataset(features.float(), labels.long())
    return DataLoader(dataset, batch_size = batch_size, sampler = sampler, drop_last= False)