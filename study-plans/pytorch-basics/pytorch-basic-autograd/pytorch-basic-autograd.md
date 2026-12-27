# Basic Autograd

A neural network can have millions of weights, yet its loss is often a single number. To decide which weights to adjust, we need to know how that number would change if we nudged each weight separately. PyTorch’s **autograd** computes all of those rates of change from the operations that produced the loss.

## One score can have several slopes

Consider two inputs, $a$ and $b$. We’ll square the gap between them and add $a$ to get a score $s$.

$$
s = (a-b)^2 + a
$$

When $a=5$ and $b=3$, the gap is $2$ and the score is $9$. Before doing any calculus, we can predict what happens if we increase just one input.

- Increasing $a$ widens the gap and also increases the final term. Both changes push the score up.
- Increasing $b$ a little narrows the gap. The score goes down, even though we increased an input.

The slope with respect to one input while the others stay fixed is a **partial derivative**. The **gradient** collects these slopes in the same order as the inputs.

## The forward pass records dependencies

Call the gap $d$ and its square $q$. The **forward pass** computes the values in order.

$$
\begin{aligned}
d &= a-b = 2 \\
q &= d^2 = 4 \\
s &= q+a = 9
\end{aligned}
$$

With gradient tracking enabled, PyTorch records which operations connect these values. This record is the **computation graph**. The original inputs $a$ and $b$ are **leaves** because no earlier operation in this graph produced them.

Notice where $a$ appears. It enters the subtraction at the beginning and the addition at the end. Both paths matter when we work backward.

## Multiply slopes along a path

The **backward pass** starts at the score. Its slope with respect to itself is $1$. The final addition passes that $1$ to both $q$ and $a$ because increasing either term by one increases their sum by one.

Now follow the path through $q$. To see why the slope of the square is $2d$, increase the gap by a small amount $h$. The change in its square is

$$
(d+h)^2-d^2=2dh+h^2.
$$

Dividing by $h$ gives the change per unit, $2d+h$. As $h$ shrinks toward zero, the slope approaches $2d$. At our gap of $2$, that slope is $4$.

The notation $\partial s/\partial d$ describes how quickly the score changes as the gap changes. We can find it by multiplying the slopes of the two steps that connect them.

$$
\frac{\partial s}{\partial d}
= \frac{\partial s}{\partial q}
  \frac{\partial q}{\partial d}
= 1 \times 4 = 4
$$

This multiplication is the **chain rule**. Since $d=a-b$, a small increase in $a$ increases the gap by the same amount, while an increase in $b$ decreases it. The slope along the path from $a$ is $4 \times 1 = 4$. Along the path from $b$ it is $4 \times (-1) = -4$.

## Add contributions when paths meet

The direct path from $a$ to the final addition contributes another $1$. There is only one path from $b$.

$$
\begin{aligned}
\frac{\partial s}{\partial a} &= 4 + 1 = 5 \\
\frac{\partial s}{\partial b} &= -4
\end{aligned}
$$

For input $[5,3]$, the score is $9$ and the gradient is $[5,-4]$. The signs agree with our predictions. Increasing $b$ by $0.01$ should lower the score by about $0.04$. The new score is $1.99^2 + 5 = 8.9601$.

## What the final sum does

In this exercise, each tensor entry contributes through a cubic term and a linear term. Those two paths meet at the same input, just as the two paths for $a$ did above.

The final sum produces a scalar. Each term receives a slope of $1$ from that sum, and autograd traces its dependencies back to the corresponding input. That is why a vector of three inputs has three gradient entries even when the output is one number.

## Why tracking has to start early

The supplied tensor starts with tracking disabled. PyTorch needs the graph from the forward pass to trace these paths. Enabling tracking after the calculation cannot recover operations it already performed.