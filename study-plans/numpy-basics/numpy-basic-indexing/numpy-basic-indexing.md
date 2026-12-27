# Basic Indexing

A slice takes a continuous region from a larger array. If each row holds a day of readings and each column belongs to a sensor, a rectangular slice can select a range of days and a range of sensors together.

## Positions and boundaries

NumPy counts positions from zero. In the row $[7, 4, 9, 6]$, position $1$ holds $4$. A slice starting at $1$ and stopping at $3$ includes positions $1$ and $2$, giving $[4, 9]$.

The start is **inclusive** and the stop is **exclusive**. Think of the stop as the boundary before the next group begins. Two adjacent slices can share a boundary without sharing a value.

## Counting from the end

A negative bound counts backward from the end of its own axis. The last position is $-1$, the one before it is $-2$. On an axis of length four, $-1$ and $3$ refer to the same position.

Consider three days of readings from four sensors.

$$
\begin{bmatrix}
7 & 4 & 9 & 6 \\
5 & 8 & 2 & 3 \\
1 & 6 & 4 & 7
\end{bmatrix}
$$

Take rows starting at $1$ and stopping at $3$. For columns, start at $1$ and stop at $-1$. The last column is the excluded boundary, so the selected columns are $1$ and $2$.

$$
\begin{bmatrix}8 & 2 \\ 6 & 4\end{bmatrix}
$$

## A narrow rectangle is still a table

If we move the row stop back to $2$, only the middle day remains. The region now has shape $(1, 2)$. Selecting a range of rows preserves the row axis even when that range contains a single row.
