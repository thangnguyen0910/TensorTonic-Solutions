# Outer Sum

Suppose a café offers three drinks and two snacks. A customer can choose any drink with any snack. The **outer sum** gives each possible combination a place in a table, even when the two price lists have different lengths.

## One choice per axis

Let the drink prices be $[2, 5, 7]$ and the snack prices be $[1, 4]$. Use one row per drink and one column per snack.

The first row keeps the drink price at $2$ while the snack price changes. Its totals are $2+1=3$ and $2+4=6$. Moving down the first column keeps the snack price at $1$ while the drink changes.

$$
\begin{bmatrix}
3 & 6 \\
6 & 9 \\
8 & 11
\end{bmatrix}
$$

The two totals of $6$ represent different orders. The position of each total tells us which choices produced it.

## How broadcasting forms the grid

**Broadcasting** lets NumPy combine arrays whose axes have compatible lengths. It compares dimensions starting from the right. Two lengths are compatible when they are equal or one of them is $1$. A missing leading dimension behaves like a dimension of length one.

Think of the drinks as a column of shape $(3, 1)$ and the snacks as a row of shape $(1, 2)$. The single price in each drink row applies across both columns. The single row of snack prices applies to all three drinks. The result has shape $(3, 2)$.

Two flat lists of equal length would line up position by position. That would pair the first drink with the first snack and miss the other combinations.
