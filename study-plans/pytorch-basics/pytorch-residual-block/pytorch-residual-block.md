# Residual Block

Consider a feature map that already responds strongly to the edges of an object. A later layer might improve the representation by sharpening a few boundaries while preserving most of the existing signal.

A **residual block** gives the input two paths. The shortcut carries the original features unchanged to an addition. The other path learns a correction, called the residual. The two paths meet at corresponding positions in each channel.

## Why the shapes match

A 3 × 3 convolution looks one cell in every direction from its center. At an edge, some of those neighbors would fall outside the feature map. One layer of zeros around the map lets the kernel visit every original position with stride one.

The convolution can mix information across channels. Keeping the number of output channels equal to the number of input channels lets the block add the two paths directly.

## What normalization uses at evaluation time

Each channel has a stored mean and variance, along with a learned scale and shift. During evaluation the stored statistics stay fixed. A sample gives the same result whether it appears alone or beside a very different sample.

For a channel value $u$, the normalized and adjusted value is

$$
\gamma\frac{u-\mu}{\sqrt{v+\epsilon}}+\beta
$$

Here $\mu$ and $v$ are the stored mean and variance. The scale $\gamma$ and shift $\beta$ determine how much of the normalized signal passes on. The small positive $\epsilon$ keeps the denominator away from zero.

## Why the last activation matters

The second normalization can produce negative corrections. If an input value is 3 and its correction is −2, their sum is 1. Applying ReLU to the correction too early would discard the −2 and leave 3.

The final ReLU clips the sum. An input of −3 with a correction of 1 therefore produces zero. Even a zero correction preserves only the nonnegative part of the input in this block.

## The shortcut during learning

Before the final activation, a change in the input reaches the sum directly as well as through the learned path. This gives gradients a short route through the block wherever the final ReLU is active.