import torch

def neuron_backward(inputs: torch.Tensor, weights: torch.Tensor, bias: torch.Tensor, upstream_gradient: torch.Tensor) -> tuple:
    """
    Returns a tuple of tensors: output, input gradients, weight gradients, bias gradient.
    """
    a = torch.dot(weights, inputs) + bias 
    y = torch.tanh(a)

    gradients = upstream_gradient * (1 - y * y)
    return (y, gradients * weights, gradients * inputs, gradients)
