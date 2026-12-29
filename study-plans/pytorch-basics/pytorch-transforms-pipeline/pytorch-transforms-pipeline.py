import torch

class TransformPipeline:
    def __init__(self, mean: list, std: list):
        self.mean = torch.as_tensor(mean, dtype = torch.float32).view(-1, 1, 1)
        self.std = torch.as_tensor(std, dtype = torch.float32).view(-1, 1, 1)

    def __call__(self, image: torch.Tensor) -> torch.Tensor:
        """
        Returns a normalized float32 tensor with shape (C, H, W).
        """
        image = image.permute(2, 0, 1) / 255
        return (image - self.mean) / self.std
