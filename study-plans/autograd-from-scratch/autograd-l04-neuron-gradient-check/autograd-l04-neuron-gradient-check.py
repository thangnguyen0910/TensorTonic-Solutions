import torch

def y(a):
    return torch.tanh(a)
def activation(inputs: torch.Tensor, weights: torch.Tensor, bias: torch.Tensor):
    return torch.dot(weights, inputs) + bias
    
def neuron_gradient_check(inputs: torch.Tensor, weights: torch.Tensor, bias: torch.Tensor, h: float) -> tuple:
    """
    Returns five tensors: analytic/numerical weight gradients, analytic/numerical bias gradients, maximum error.
    """
    a = activation(inputs, weights, bias)
    output = y(a)
    gradient = 1 - output * output 

    analytic_gradients = gradient * inputs 
    analytic_bias = gradient

    increase_a = a + h * inputs 
    increase_y = y(increase_a)
    numerical_gradients = (increase_y - output) / h 

    increase_b = a + h 
    increase_y_bias = y(increase_b)
    numerical_bias = (increase_y_bias - output) / h 

    weight_err = (numerical_gradients - analytic_gradients).abs()
    bias_err = (numerical_bias - analytic_bias).abs().reshape(1)
    max_err = torch.cat([weight_err, bias_err]).max()
    return analytic_gradients, numerical_gradients, analytic_bias, numerical_bias, max_err
    
    
