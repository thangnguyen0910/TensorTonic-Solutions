# Row Scaling

A row can represent a single recording, with one column per measurement. If a sensor used a different gain during each recording, all the values from the same recording need the same correction. **Row scaling** assigns one multiplier to each row.

## Following a weight across the row

Consider two recordings with three readings each.

$$
\begin{bmatrix}
4 & 8 & 2 \\
3 & 5 & 7
\end{bmatrix}
$$

The first recording needs a weight of $0.5$ and the second a weight of $2$. Every reading in the first row is halved, while every reading in the second row doubles.

$$
\begin{bmatrix}
2 & 4 & 1 \\
6 & 10 & 14
\end{bmatrix}
$$

The readings stay in their original positions. Only their magnitudes change.

## Why the weights need a column

Broadcasting aligns dimensions from the right. For a table of shape $(2, 3)$, a flat pair of weights has shape $(2,)$. Its length would be compared with the three columns, causing a mismatch.

A column of weights has shape $(2, 1)$. Its two rows line up with the two recordings. The one entry in each row can then apply across all three readings.

## The square table trap

On a two-by-two table, two flat weights happen to fit the column count. The calculation can run while applying a different weight to each column. To check the direction, follow two nonzero entries across the same row. Both should have been multiplied by the same number.
