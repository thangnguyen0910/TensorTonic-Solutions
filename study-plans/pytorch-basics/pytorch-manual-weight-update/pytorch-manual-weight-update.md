# Manual Weight Update

Suppose a model predicts a price that is too low. Increasing its bias raises every prediction. Increasing the weight on a feature raises some predictions and can lower others, depending on the sign of that feature. The gradient tells us which changes would reduce the loss near the current parameter values.

## How a parameter affects a prediction

For one feature $x$, a linear model predicts

$$
\hat y = wx + b
$$

A change of 0.1 in the bias changes every prediction by 0.1. The same change in the weight moves a prediction by $0.1x$. If the feature is zero, that example gives no information about the weight. It can still give a strong signal about the bias.

For a batch, the loss combines the errors from all the predictions. Several examples might agree that the bias is too low while disagreeing about the weight. Each trainable parameter gets its own gradient, with the same shape as that parameter.

## Reading a slope

Imagine a single input of 2, a weight of 1 and a bias of 0. The prediction is 2. If the target is 3, the squared error is 1. Raising the prediction a little would reduce the loss, so the slope of the loss with respect to the prediction is negative.

At this point that slope is −2. The bias affects the prediction one for one, so its gradient is −2. The weight has twice as much influence because the input is 2, giving it a gradient of −4.

With a learning rate of 0.1, the weight increases by 0.4 and the bias by 0.2. Together those changes bring the prediction to 3. The original loss was 1, even though the updated model now fits this example exactly.

## Why step size matters

A gradient describes the slope locally. A small move against it usually lowers the loss, but a large move can cross the minimum and end up farther away. In the same example, doubling the learning rate would move the prediction to 4. The error would change sign and the squared loss would be back at 1.

## Parameters and gradients have different lifetimes

Autograd records how the model produced the loss so it can trace the effect of each parameter. The parameter change belongs to training the model for the next prediction. Recording that change as part of the original calculation would mix two different points in time.

After the update the model needs its new weights and bias. The gradients still describe the old prediction. Clearing them leaves the learned values intact and keeps the next batch independent.