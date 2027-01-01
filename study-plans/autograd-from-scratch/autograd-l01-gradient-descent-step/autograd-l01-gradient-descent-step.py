import numpy as np

def gradient_descent_step(values: list, gradients: list, learning_rate: float) -> tuple[list, float]:
    """
    Returns a fresh list of updated values and the predicted objective change.
    """
    values = np.asarray(values, dtype = np.float64)
    gradients = np.asarray(gradients, dtype = np.float64)

    new_values = values - learning_rate * gradients
    delta_loss = np.dot(gradients, new_values - values)

    return new_values, delta_loss
