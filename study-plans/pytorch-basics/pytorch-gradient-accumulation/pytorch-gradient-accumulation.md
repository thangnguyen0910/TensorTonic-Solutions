# Gradient Accumulation

A large batch can give a model a more representative mix of examples, but the intermediate values needed for backpropagation may take more memory than the device has. A **micro-batch** is a smaller piece of that batch. The model can release one piece’s intermediate values while keeping its contribution to the gradient.

## What makes several examples one batch

Suppose two examples pull a weight in opposite directions. The first asks for a larger weight and the second asks for a smaller one. To compare those requests fairly, both examples need to see the same starting point.

For two losses evaluated at a common weight vector $w$, the gradient of their mean is

$$
\nabla L_{\text{mean}}(w)
= \frac{\nabla L_1(w)+\nabla L_2(w)}{2}
$$

Differentiation distributes over a sum. That is why separate backward passes can produce the same update as one larger batch here. Each micro-batch represents one example, so each contribution has the same weight.

If the first example changes the weights immediately, the second gradient describes a different point on the loss surface. Even a smaller learning rate on each individual step generally produces a different result.

## How much each example contributes

For a single weight, imagine gradients of 6 and −2. The positive gradient pushes the weight down, and the negative one pushes it up. The sum is 4 and the mean is 2. A learning rate of 0.1 gives a decrease of 0.2.

Using the sum would double that change. More generally, with $K$ examples, using the sum scales the step by $K$. Repeating a group of identical examples makes this easy to see. The mean direction and size stay the same however many copies there are.

For a vector of weights, the same reasoning applies separately to each coordinate. Two examples can agree about one feature and cancel each other’s influence on another.

## What survives an update

PyTorch accumulates successive gradient contributions on a trainable leaf tensor. During a group this behavior is useful. Once the weights change, the accumulated values describe the previous group at the previous weights. Including them again gives old examples extra influence.

The **last mean gradient** is a record of the step just taken. Imagine a weight of 1 moving to 0.8 because its mean gradient was 2. Measuring the slope again at 0.8 could give a different number. Clearing the temporary sum also has a different meaning from erasing the record of what moved the weight.