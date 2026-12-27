# Reshaping Arrays

A table of readings can represent several sensors measured at the same times. A model may expect one long sequence, a row for each time, or a collection of tables. Each arrangement gives a different meaning to a position even when the numbers stay the same.

## Reading one row at a time

Suppose the first sensor records $4, 7, 6$ and the second records $9, 2, 8$. The table has shape $(2, 3)$.

$$
\begin{bmatrix}
4 & 7 & 6 \\
9 & 2 & 8
\end{bmatrix}
$$

**Flattening** in row order finishes the first sensor's readings before moving to the next. The result is a vector of shape $(6,)$.

$$
[4, 7, 6, 9, 2, 8]
$$

The vector keeps the order, but it no longer records where one sensor's readings end. To reconstruct the original table, we also need the row length.

## Exchanging the two axes

A **transpose** makes each time a row and each sensor a column. The first readings from both sensors now sit side by side.

$$
\begin{bmatrix}
4 & 9 \\
7 & 2 \\
6 & 8
\end{bmatrix}
$$

The shape becomes $(3, 2)$. Simply splitting the flat sequence into pairs would give a first row of $[4, 7]$, which mixes two times from one sensor.

## One table in a batch

A **batch** groups several examples of the same shape. If the entire table represents one experiment, adding a leading axis of length one gives shape $(1, 2, 3)$. Its axes count experiments, sensors and times.

There are still $1 \times 2 \times 3 = 6$ readings. A second experiment would increase the first dimension to two while leaving the other dimensions alone.
