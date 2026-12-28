# Activation Functions

Suppose a neuron gives a patch of an image a positive score when it detects a bright edge and a negative score when it detects the opposite pattern. Should the next layer know how strong that opposite pattern was? The **activation function** determines how much of that information passes through.

## Why a bend in the curve matters

Imagine one layer doubles a number $x$ and adds one. A second layer triples the result. Together they still describe a straight line.

$$
3(2x+1)=6x+3
$$

Now place **ReLU** between the two layers. It sets negative values to zero, so the second layer receives zero whenever $2x+1$ is negative. The switch happens at $x=-0.5$, where the first layer gives zero. Call the final output $y$.

$$
y=
\begin{cases}
0 & x \leq -0.5 \\
6x+3 & x > -0.5
\end{cases}
$$

The graph is flat on the left and rises on the right. A single straight line cannot do both. Combining neurons with bends at different points lets a network learn more complex patterns.

## What happens to negative inputs

An activation acts **element by element**. Take a small tensor of scores and compare the results of two activations.

$$
x=\begin{bmatrix}-2 & 1 \\ 0 & -5\end{bmatrix}
$$

Let $R$ be the output of ReLU and $L$ the output of **Leaky ReLU**.

$$
\begin{aligned}
R
&=\begin{bmatrix}0 & 1 \\ 0 & 0\end{bmatrix} \\[6pt]
L
&=\begin{bmatrix}-0.02 & 1 \\ 0 & -0.05\end{bmatrix}
\end{aligned}
$$

ReLU makes the two negative scores indistinguishable. Leaky ReLU keeps one percent of each negative score in this exercise. Both outputs keep the original shape, and changing the top-left entry affects only the top-left result.

The difference also matters during training. Recall that the backward pass multiplies slopes along a path. For a negative input, ReLU has slope $0$ and Leaky ReLU has slope $0.01$. If the gradient arriving from the next layer is $4$, the gradient reaching that input is $0$ through ReLU and $0.04$ through Leaky ReLU.

## How sigmoid and tanh compress scores

**Sigmoid** and **tanh** both give smooth curves. Compare their outputs for the same three inputs, rounded to four decimal places.

| Input | Sigmoid | Tanh |
| ---: | ---: | ---: |
| $-1$ | $0.2689$ | $-0.7616$ |
| $0$ | $0.5$ | $0$ |
| $1$ | $0.7311$ | $0.7616$ |

Sigmoid maps scores into the range from $0$ to $1$. In a binary classifier, a score of zero corresponds to a predicted probability of $0.5$. Tanh is centered at zero and preserves the sign of the score, which is useful when opposite directions carry different meanings.

## How saturation affects the gradient

As the input grows, the term $e^{-x}$ in the sigmoid denominator shrinks toward zero. The denominator gets closer to one, leaving very little room for the output to rise.

Increasing the input from $0$ to $1$ raises the sigmoid output by about $0.231$. Increasing it by the same amount from $5$ to $6$ raises the output by only about $0.004$.

This is **saturation**. As the output approaches a limit, the curve gets flatter. The small slope also reduces the gradient passed back through that activation.

## A finite output can hide an overflow

For a large positive input, the numerator and denominator of tanh are both dominated by the same exponential. Their ratio approaches $1$. But at $x=100$, that exponential is already too large for float32.

$$
\begin{aligned}
e^{100} &\approx 2.69 \times 10^{43} \\
\text{Float32 maximum} &\approx 3.40 \times 10^{38}
\end{aligned}
$$

If both parts overflow to infinity, their ratio becomes undefined. A useful property of fractions is that scaling the top and bottom by the same nonzero factor leaves the ratio unchanged. That gives us a way to keep intermediate values small even at the ends of the input range.