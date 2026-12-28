# Concat and Correlate

Two features can move together within each group of observations and still show the opposite relationship when the groups are combined. **Pearson correlation** measures how closely two variables follow a straight-line relationship. The group of observations we choose determines the centre from which we measure that relationship.

## Why deviations matter

Suppose each row records a pair of measurements, $x$ and $y$. Subtract each column's mean from its values. A positive deviation means a reading lies above its own column's mean.

When both deviations have the same sign, their product is positive. When they have opposite signs, their product is negative. Adding these products across the rows measures whether the two columns tend to move together.

The sum also depends on the units. To make the comparison independent of scale, divide by the product of the lengths of the two centred columns. If $u$ and $v$ are those columns, their correlation is

$$
r = \frac{u \cdot v}{\lVert u\rVert_2 \lVert v\rVert_2}
$$

The dot product $u \cdot v$ is the sum of the paired products. Each length is the square root of the sum of squared deviations. A constant column would have zero length after centring, so its correlation would be undefined.

## When two positive relationships combine

Consider two groups, each with three observations and two features.

$$
a=\begin{bmatrix}1&7\\2&8\\3&9\end{bmatrix}
$$

$$
b=\begin{bmatrix}7&1\\8&2\\9&3\end{bmatrix}
$$

Within the first group the column means are $2$ and $8$. Both centred columns are $[-1, 0, 1]$. Their paired products sum to $2$ and each length is $\sqrt{2}$, so the correlation is $1$. The second group has the same pattern around means $8$ and $2$.

Across all six observations, both means become $5$. The first observation now has deviations $-4$ and $2$, with product $-8$. In fact every pair of deviations has opposite signs. Their products sum to $-50$ and each column's squared deviations sum to $58$.

$$
r = \frac{-50}{58} \approx -0.86
$$

The combined correlation is negative even though each group has correlation $1$. Averaging the two correlations would miss the difference between the group centres.

## Reading the three matrices

Each matrix compares **columns**. A feature has correlation $1$ with itself, and exchanging the two features leaves their correlation unchanged. That gives a diagonal of ones and matching values on either side of it.

Joining the observations adds rows while preserving the two features. Each correlation matrix therefore stays two-by-two. Stacking the results for the first group, the second group and the combined data gives shape $(3, 2, 2)$.
