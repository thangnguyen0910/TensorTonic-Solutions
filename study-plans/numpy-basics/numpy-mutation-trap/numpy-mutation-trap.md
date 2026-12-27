# Mutation Trap

When we limit extreme values, we often need the original readings to see how much changed. A common surprise in NumPy is that editing a selected row can change the table it came from. Two names can refer to the same stored numbers.

## A view shares the underlying values

Imagine converting a list of readings into this array.

$$
\begin{bmatrix}
4 & 6 & 3 \\
-2 & 5 & 12
\end{bmatrix}
$$

Selecting its last row by a single integer gives a **view**. The view has shape $(3,)$ and refers to the same three positions in memory as the second row of the array. Writing $0$ into the first position of the view also changes $-2$ in the table.

Giving the view another name does not create independent storage. Both names still lead to the same values.

## What disappears during clipping

**Clipping** moves values outside an interval to the nearest boundary. With bounds $0$ and $8$, the value $-2$ rises to $0$, the $5$ stays put and the $12$ falls to $8$.

The two rows we want to compare are

$$
\begin{bmatrix}
-2 & 5 & 12 \\
0 & 5 & 8
\end{bmatrix}
$$

If the clipping overwrites the only copy of the original readings, both rows will show $[0, 5, 8]$. The final $8$ could have come from $8$, $12$ or any larger number. Once the original is lost, clipping cannot be reversed.

## When independent storage matters

A **copy** has its own storage, so a later write to one array leaves the other alone. A calculation that produces a separate result can also preserve the source without an extra copy.

The distinction becomes visible only when something changes. A row already inside the bounds would look identical before and after clipping even if the two rows accidentally shared storage.
