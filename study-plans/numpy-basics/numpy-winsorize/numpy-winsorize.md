# Winsorize

One unusually large reading can pull a column's average far from the rest of its values. **Winsorization** limits the influence of extreme readings by bringing them back to chosen boundaries. Each observation keeps its place, so other measurements from that observation stay aligned.

## Locating a percentile

A percentile describes a position in a sorted group of values. Imagine a column whose readings, in their original order, are $[30, 2, 10, 6]$. Sorting them for the purpose of locating the boundaries gives

$$
[2, 6, 10, 30]
$$

Four values have three gaps between the first and last positions. With linear interpolation, the position of percentile $q$ among $m$ values, counting from zero, is

$$
(m-1)\frac{q}{100}
$$

The 25th percentile lies at position $0.75$. It falls three quarters of the way from $2$ to $6$, so the lower boundary is $2+0.75(6-2)=5$.

The 75th percentile lies at position $2.25$. A quarter of the way from $10$ to $30$ gives an upper boundary of $15$. Neither boundary had to appear in the original data.

## Returning to the original order

With limits $5$ and $15$, the first reading $30$ falls to $15$ and the second reading $2$ rises to $5$. The other two stay inside the interval. In the original row order, the column becomes $[15, 5, 10, 6]$.

The sorted order was useful for locating the boundaries. Keeping it for the output would attach the readings to different observations.

## Remembering which values changed

For the original column, the lower mask is $[0, 1, 0, 0]$ and the upper mask is $[1, 0, 0, 0]$. A reading exactly on a boundary stays there and receives a zero in both masks.

After clipping, a value of $15$ could be an original $15$ or a much larger reading brought down to $15$. The clipped value alone cannot tell us which happened. The masks preserve that information.

## Each column has its own scale

A column of temperatures and a column of distances can have very different ranges. The percentile levels are shared, but each column has its own pair of limits. In a constant column both limits coincide with the common value, so no entry changes and neither mask marks a position.
