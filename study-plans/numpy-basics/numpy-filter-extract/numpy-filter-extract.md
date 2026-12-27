# Filter and Extract

Sometimes the next calculation needs only the readings that passed a check. If we want the average of readings above a limit, keeping a zero for every rejected value would count rejected readings in the denominator and pull the average toward zero. **Extraction** collects just the qualifying values.

## Which rows are eligible

Suppose the rows below represent successive days. We want readings above $6$ from the last two days.

$$
\begin{bmatrix}
9 & 2 & 8 \\
7 & 6 & 1 \\
5 & 8 & 7
\end{bmatrix}
$$

The last two rows begin at position $-2$, which is position $1$ in this three-row table. A stop of $3$ lies just past the last row. The $9$ and $8$ in the first row never enter the comparison.

## Reading the matches in order

In the middle row, only $7$ is strictly greater than $6$. The final row contributes $8$ followed by $7$. Reading left to right and then moving down gives

$$
[7, 8, 7]
$$

Both occurrences of $7$ count because they came from different measurements. Sorting would also lose information about which match came first.

## Why the result has one axis

The selected rows can contribute different numbers of matches. Here one row contributed one value and another contributed two. A single sequence holds them without inventing entries to fill a rectangle.

If the threshold rises to $8$, the selected rows contribute no values. The sequence then has shape $(0,)$. A sequence containing one zero would instead mean that a real measurement had qualified.
