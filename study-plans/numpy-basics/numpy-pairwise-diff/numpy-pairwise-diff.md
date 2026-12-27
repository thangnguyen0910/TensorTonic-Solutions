# Pairwise Differences

A race result tells us each runner's time. To see how far ahead or behind each runner finished, we can compare every time with every other time. A **signed difference** keeps track of which runner took longer.

## Reading a comparison

Suppose three runners finish in $8$, $5$ and $8$ seconds. Use the same runner order along both axes of a comparison table. Each entry is the row time minus the column time.

The first runner took $8-5=3$ seconds longer than the second. Looking at the same pair in reverse gives $5-8=-3$.

$$
\begin{bmatrix}
0 & 3 & 0 \\
-3 & 0 & -3 \\
0 & 3 & 0
\end{bmatrix}
$$

Every diagonal entry is zero because it compares a runner with themselves. The zeros in the opposite corners have a different explanation. Two distinct runners finished together, so each still needs a row and a column.

## Two directions from one list

Think of the times once as a column of shape $(3, 1)$ and once as a row of shape $(1, 3)$. The column supplies the value that stays fixed across each row of comparisons. The row supplies the values being subtracted.

Broadcasting lets these two arrangements cover all nine pairs at once. Two flat copies would line up identical positions, producing only the three self-comparisons.

## Checking the sign

Reflecting an entry across the diagonal swaps the two runners. Its sign must reverse unless the difference is zero. Taking an absolute value would make the table symmetric and erase the direction of the comparison.
