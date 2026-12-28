# Tile and Diff

A short recording can stand in for a repeating cycle. To measure how the signal changes over several cycles, we need the transitions inside each copy and the transition from the end of one copy to the beginning of the next.

## Repeating a whole block

Imagine two sensors sampled at two successive times. Each row is one time and each column is one sensor. Repeating the recording twice gives the table $T$.

$$
T=\begin{bmatrix}
3 & 7 \\
8 & 5 \\
3 & 7 \\
8 & 5
\end{bmatrix}
$$

The third row starts a new cycle. Repeating each row individually would instead hold the first reading steady for an extra time step and change the transitions we measure.

## The change across a boundary

A **forward difference** measures the next reading minus the current one. From the first row to the second, the first sensor rises by $8-3=5$ and the second falls by $5-7=-2$.

From the second row to the third, the signal returns to its starting values. That change is $[-5, 2]$. Computing the differences within a single copy and then repeating them would miss this return.

## Aligning each change with its starting row

Four readings in time give just three transitions. To keep each change in the same row as its starting reading, the difference table $D$ reserves the last row for zeros.

$$
D=\begin{bmatrix}
5 & -2 \\
-5 & 2 \\
5 & -2 \\
0 & 0
\end{bmatrix}
$$

The final zeros indicate that there is no next row in the recording. Earlier zeros would indicate a measured lack of change. Only the very last row needs this special treatment, regardless of the number of copies.

Stacking $T$ and $D$ gives two layers with matching row and column positions. In this example the shape is $(2, 4, 2)$.
