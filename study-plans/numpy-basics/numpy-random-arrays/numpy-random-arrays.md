# Random Array Generation

Random numbers let us try the same model with different starting weights. When we compare two training methods, we often want both to start with exactly the same weights. A **seed** makes it possible to repeat a random experiment.

## A seed fixes a sequence

A random number generator keeps an internal state that changes each time it produces a value. The seed determines where that sequence starts. Two fresh generators of the same kind, started with the same seed and asked for the same draws, agree.

Imagine the next four values in a sequence are $0.12$, $0.81$, $0.47$ and $0.36$. Filling two rows in order places them like this.

$$
\begin{bmatrix}
0.12 & 0.81 \\
0.47 & 0.36
\end{bmatrix}
$$

A second draw from that generator continues with the fifth value. Starting fresh with the original seed replays the first four. Giving those four values a single row changes their arrangement without changing their order.

## What the distribution controls

The **distribution** describes which values are likely across many draws.

- A **uniform** draw here lies between $0$ inclusive and $1$ exclusive. Equal-length intervals such as the first and last quarter of that range have equal probability.
- A **standard normal** draw can be negative or greater than $1$. Values cluster around zero, and large magnitudes are less common. The distribution has mean $0$ and standard deviation $1$.

Those statistics describe the distribution. Four normal draws can easily have a positive average. Forcing their average to zero would change the sample.

## Keeping an experiment independent

A program might use randomness both to initialize weights and to shuffle training examples. If they share a generator, drawing extra weights changes the next shuffle. A **local generator** gives this exercise its own sequence, leaving the rest of the program's random state alone.
