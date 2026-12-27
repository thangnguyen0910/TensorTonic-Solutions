# Zeros and Ones

Before a quiz starts, we know how many students and questions there are. That is enough to lay out a score sheet even though nobody has earned a point yet. The calculation we plan to do determines which value belongs in each cell at the start.

## Starting a total at zero

Imagine two students answering three questions each. We can give each student a row and each question a column. With no points awarded, the scores look like this.

$$
\begin{bmatrix}
0 & 0 & 0 \\
0 & 0 & 0
\end{bmatrix}
$$

If the first student earns $1.5$ points on the second question, that cell becomes $0 + 1.5 = 1.5$. Starting at **zero** leaves the first amount we add unchanged.

## Starting a weight at one

Suppose we also keep a weight for each score. A weight of $2$ doubles a score and a weight of $0.5$ halves it. Until we decide to adjust a score, its weight should leave it alone.

$$
\begin{bmatrix}
1 & 1 & 1 \\
1 & 1 & 1
\end{bmatrix}
$$

Multiplying $1.5$ by **one** keeps the score at $1.5$. A zero weight would erase the contribution of that question.

## Shape and storage

Both tables have shape $(2, 3)$. The **fill value** determines what goes into each of the six positions. It cannot tell us whether the rows and columns were swapped, since every entry looks the same. Check the number of rows and columns separately.

The starting values are whole numbers, but scores and weights can change by fractions. Using **float64** allows those later values to fit in the same array.
