# Row Extremes

A monitoring system might record several measurements for each machine. The largest reading tells us how high the temperature rose, while its position tells us when that happened. **Row extremes** keep both pieces of information for each machine.

## Values and positions answer different questions

Suppose the readings are

$$
\begin{bmatrix}
4 & 9 & 2 & 9 \\
7 & 3 & 3 & 5
\end{bmatrix}
$$

In the first row, the maximum is $9$ and the minimum is $2$. Counting columns from zero, the minimum occurs at column $2$. The maximum appears at columns $1$ and $3$.

When the same extreme occurs more than once, the first occurrence is the one with the smallest column index. That gives column $1$ for the first row's maximum and column $1$ for the second row's minimum.

## Keeping a column for each machine

A row of four readings contributes four summaries. The summaries describe the maximum, its column, the minimum and its column. Placing the two machines side by side gives

$$
\begin{bmatrix}
9 & 7 \\
1 & 0 \\
2 & 3 \\
2 & 1
\end{bmatrix}
$$

Reading down the second column tells us that the second machine reached $7$ at position $0$ and $3$ at position $1$. Looking back at those two positions in the original row confirms both values.

## When all readings agree

If every reading in a row is $6$, the maximum and minimum are both $6$. Every position is tied, so both indices are zero. The first reading is also the earliest occurrence of each extreme.

The output stores all four summaries together as **float64**. An index displayed as $1.0$ still refers to the second column of the original row.
