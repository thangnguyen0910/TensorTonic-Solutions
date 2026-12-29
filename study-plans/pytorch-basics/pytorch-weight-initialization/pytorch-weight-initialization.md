# Weight Initialization

Before training begins, a layer already has to produce useful signals. If two hidden units start with identical weights and biases and receive the same learning signal, they can keep learning the same feature. Random starting weights give them a chance to respond differently. The size of those weights matters too.

## Why a wider layer needs smaller weights

One output unit adds a weighted contribution from every input. The number of contributions is its **fan-in**. The number of output units a single input feeds is its **fan-out**.

Suppose the inputs are independent, centered and have variance one. If the weights are also independent and centered, with variance $v$, the variance of the weighted sum is approximately

$$
\operatorname{Var}(z) = n_{\text{in}}\,v
$$

A unit receiving 100 inputs would have ten times the output variance of a unit receiving 10 inputs at the same weight scale. Across many layers, repeated growth can make predictions unstable. Repeated shrinkage can make different inputs hard to tell apart.

## Xavier and He use different information

**Xavier initialization** balances two directions. On the forward pass, a unit collects signals from its inputs. On the backward pass, gradients can arrive from many outputs. Xavier takes both widths into account. Increasing either width reduces its target variance.

**He initialization** here focuses on the forward pass through a ReLU. For a symmetric signal, ReLU discards the negative half. That roughly halves the average squared signal. He allows more variance in the incoming weights to compensate.

For 100 inputs and 100 outputs, Xavier gives a variance of 0.01 and He gives 0.02. Doubling the number of outputs while keeping the inputs fixed changes Xavier’s scale and leaves this version of He unchanged.

## Uniform and normal describe the shape

A uniform distribution spreads probability evenly across a finite interval. A normal distribution concentrates values near zero and occasionally produces a weight several standard deviations away. They can have the same variance and still look different in a histogram.

For a uniform distribution from $-a$ to $a$, the variance is $a^2/3$. For a normal distribution the variance is the square of its standard deviation. That difference explains why a uniform limit and a normal standard deviation have different numerical values for the same target spread.

## What a small matrix can show

A distribution with mean zero can easily produce six weights whose average is positive. The target describes many draws. A seed makes a particular sequence repeatable, which lets a small example show the exact values to expect without requiring that sample to match the theoretical mean.