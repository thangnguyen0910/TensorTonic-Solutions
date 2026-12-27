# Norm-Gated Linear Transform

A model can combine several input measurements into a new set of features. A **gate** decides whether the resulting signal is strong enough to keep. The decision here depends on the combined size of the new features for one observation.

## What a linear transform changes

Each row of $X$ represents an observation with $d$ input features. Each column of the weight matrix $W$ describes how to combine those features into one output. With $n$ observations and $k$ output features, the transformed table $Z$ has shape $(n, k)$.

Imagine one observation $[1, 2]$ and the following weights.

$$
W = \begin{bmatrix}
1 & 2 \\
1 & -1
\end{bmatrix}
$$

The first column adds the inputs, giving $1+2=3$. The second doubles the first input and subtracts the second, giving $2-2=0$. The transformed row is $[3, 0]$. A feature can disappear when contributions cancel.

## Measuring the whole row

The **Euclidean norm** measures the distance of a row from the origin. For a transformed row with two entries $u$ and $v$, that distance is

$$
\sqrt{u^2+v^2}
$$

Squaring keeps a negative component from cancelling a positive one. With more features, every component contributes its square to the same sum.

Our transformed row has length $3$. The input row had length $\sqrt{5}$, about $2.24$. A threshold of $3$ keeps the transformed row because equality qualifies. Measuring the input instead would reject it.

## One decision applies to every feature

Consider another transformed row $[2, -2]$. Its length is $\sqrt{8}$, just below $3$, so both entries become zero. A row $[2, -3]$ has length $\sqrt{13}$, above the threshold, so both entries survive unchanged. Even the smaller component stays.

Each observation contributes one decision. That decision extends across all $k$ features of its row. Removing a rejected row would shift the positions of later observations and break the correspondence with $X$.
