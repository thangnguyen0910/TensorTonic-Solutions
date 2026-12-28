# Dropout from Scratch

Suppose a classifier recognizes a bird almost entirely by the blue sky behind it. That shortcut works poorly on a photo taken indoors. **Dropout** makes some intermediate features temporarily unavailable during training, giving the network opportunities to learn from other features too.

## Each value gets its own random decision

The probability $p$ describes how often an individual value is dropped. A **mask** records the result of those decisions. A zero removes an entry for this pass, and a one keeps it.

Consider a small input $x$ and one possible mask $m$ when $p=0.5$.

$$
x=\begin{bmatrix}2&4\\6&8\end{bmatrix}
\qquad
m=\begin{bmatrix}1&0\\1&1\end{bmatrix}
$$

Three of the four entries survived. This can happen even though the probability of keeping each one is only one half. Each position gets its own draw, so the number of surviving entries can vary from one pass to the next.

## Why surviving values grow

Focus on the input value $6$. If it stayed at $6$ whenever it survived and became zero otherwise, its average contribution over many passes would be $3$. The next layer would receive smaller inputs during training than during evaluation.

To keep the average contribution at $6$, the surviving value needs to be $12$.

$$
\tfrac12(0)+\tfrac12(12)=6
$$

For the mask above, the output after scaling is

$$
y=\begin{bmatrix}4&0\\12&16\end{bmatrix}.
$$

Its sum is $32$, while the input sum was $20$. Scaling preserves each entry’s **expected value** over repeated draws. An individual draw can have a larger or smaller sum.

## The keep probability determines the scale

When $p=0.75$, only one quarter of the draws survive on average. Each surviving value must therefore be four times as large. More generally, let $q=1-p$ be the keep probability. For $q>0$, the average output for an input $x_i$ is

$$
(1-q)\,0 + q\frac{x_i}{q}=x_i.
$$

This convention is called **inverted dropout**. It puts the scaling in the training pass so evaluation can use the original values directly.

## A fresh mask for each pass

If every entry shared one random decision, an entire batch would disappear together or survive together. If a layer reused one mask forever, some features would never get a chance to contribute. Independent draws across positions and fresh draws across calls address different problems.

Fresh draws can produce the same mask twice, especially for small inputs. Two identical outputs alone cannot tell you whether the mask was reused.

## Training and evaluation at the endpoints

At $p=0$, all entries survive and the scale is one. At $p=1$, no entry survives. There is no finite scale that can restore the original average in that case, so training produces zeros.

During **evaluation**, dropout is inactive for every probability. Even a layer configured with $p=1$ passes the input through unchanged. The probability belongs to the layer, while the mode tells it how to behave on the current call.