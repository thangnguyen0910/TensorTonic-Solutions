# Fancy Indexing

A slice can pick consecutive rows, but a training batch might need row $2$, then row $0$, then row $2$ again. **Fancy indexing** uses a list of positions to describe exactly which entries to collect and in what order.

## Each request gets its own place

Consider a table with three rows and two columns.

$$
\begin{bmatrix}
4 & 7 \\
8 & 1 \\
5 & 9
\end{bmatrix}
$$

The row requests $[-1, 0, 2]$ refer to the last row, the first row and the row at position $2$. With three rows, $-1$ and $2$ identify the same source row. Both requests contribute to the result.

$$
\begin{bmatrix}
5 & 9 \\
4 & 7 \\
5 & 9
\end{bmatrix}
$$

Sorting the requests would change the order. Removing duplicates would lose a row. Both details matter when the output must stay aligned with another list, such as a batch of labels.

## The selected axis changes length

A list of two requests tells us how many rows or columns will be selected. We still need the other dimension to describe the result.

- **Axis 0** selects whole rows. Choosing rows $[2, 0]$ keeps both columns and gives shape $(2, 2)$.
- **Axis 1** selects whole columns. Choosing columns $[1, 0]$ keeps all three rows and gives shape $(3, 2)$. The first row becomes $[7, 4]$.

The same negative position also depends on the axis. Here $-1$ means row $2$ when selecting rows and column $1$ when selecting columns.

## Selecting nothing

An empty list makes zero requests. Selecting no rows leaves a table with shape $(0, 2)$, while selecting no columns leaves shape $(3, 0)$. Both have zero entries, but their shapes preserve different information about the original table.
