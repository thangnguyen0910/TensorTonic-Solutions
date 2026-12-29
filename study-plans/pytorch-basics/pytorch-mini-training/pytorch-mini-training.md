# Mini Training Loop

Imagine a model estimating delivery times. On its first two orders it predicts times that are too short. After learning from those orders, it might give a better estimate for the third. The third prediction already reflects part of the training data, even though the model has yet to finish its first pass.

## What changes during an epoch

An **epoch** is one pass through the training data. A **batch** is the group of samples that contributes to a single update in this exercise. With five orders and room for two at a time, the groups contain two, two and one order. The model sees five samples and changes three times.

Within a batch, all samples see the same weights and bias. Across batches, the parameters can change. That makes the order of the batches meaningful. Reversing them can change both the final parameters and the losses observed along the way.

## From a prediction to a change in the model

The loss measures how far the predictions are from their targets. With mean squared error, a miss of four minutes contributes four times as much as a miss of two minutes. Squaring also prevents an early estimate from cancelling an equally late one.

A single loss value tells us how large the errors are. The **gradient** gives different information. It describes how sensitive that loss is to each parameter. The optimizer uses these sensitivities and the learning rate to change the parameters.

PyTorch can add new gradients to ones already stored. A gradient left over from the first batch describes earlier predictions made with earlier parameters. Mixing it into the second update would give the first batch another influence, even if the second batch were predicted perfectly.

## What the reported mean measures

Suppose the first batch contains two orders and has mean loss 1. The final batch contains one order and has loss 9. Giving each batch one vote yields

$$
\frac{1+9}{2}=5
$$

Giving each order one vote yields a different answer,

$$
\frac{2\cdot1+1\cdot9}{3}\approx3.67
$$

Both numbers describe the same observations. The first answers the question in this exercise about the average loss seen at an update. The second describes the average loss per order.

## Reading the loss history

An epoch mean combines measurements from several versions of the model. Evaluating the final model on all five orders would answer a different question about how well the trained model now predicts those orders. Even for a single batch, the loss that motivated the update can differ from the loss after it.