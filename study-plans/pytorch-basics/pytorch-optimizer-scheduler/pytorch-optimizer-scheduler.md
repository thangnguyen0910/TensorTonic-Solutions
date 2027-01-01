# Optimizer Scheduler

Imagine training on the same data twice with the same starting weights. The first run takes large steps and quickly gets close to a good fit, then bounces back and forth. The second takes small steps and is still far away after several epochs. A learning rate schedule lets one run use different step sizes at different stages.

## What the rate controls

For plain stochastic gradient descent, a parameter with gradient $g$ changes by

$$
\Delta w = -\eta g
$$

If the gradient is 4, a learning rate of 0.1 moves the parameter down by 0.4. Reducing the rate to 0.05 halves the movement for that same gradient. The next batch can produce a different gradient, so even a constant rate can lead to steps of different sizes.

The optimizer changes the model parameters. The scheduler controls the rate the optimizer will use for future updates. A change in the rate by itself leaves the current predictions unchanged.

## Two ways to count progress

A batch is a group of samples used together for an update. An epoch is one pass through the data. With ten samples and batches of four, each epoch has three updates. The last update uses the remaining two samples.

Suppose a schedule halves the rate every two epochs. Six updates use the original rate before the first reduction. If the same ten samples fit in a single batch, only two updates use the original rate. In both runs the model has seen the training set twice when the rate changes.

## Which rate belongs in the history?

Consider a starting rate of 0.08 and a decay factor of 0.5 every two epochs. Epochs 1 and 2 both use 0.08. The change at the end of epoch 2 makes 0.04 available for epoch 3. After epoch 4 the rate is 0.02.

If training ends there, the model has never taken a step at 0.02. The scheduler is ready to use that rate, while the history describes the four epochs already completed.

## Reading the two curves

The staircase follows a fixed calendar. The loss curve depends on predictions, targets and the order of updates. A difficult batch can raise the mean even after a rate reduction. A sharp drop in the rate can also slow useful progress if it happens too early.

Each batch contributes the loss that motivated its update. If a small final batch has unusually large errors, it can pull the epoch mean up noticeably because each batch has equal weight in this exercise.