# Aggregation Functions

A table of quiz scores can answer two different questions. We can summarize each quiz across students, or each student across quizzes. An **aggregation** combines several measurements into a smaller set of statistics, and the chosen axis tells us which measurements belong together.

## Which axis disappears

Suppose each row is a student and each column is a quiz.

$$
\begin{bmatrix}
4 & 7 & 9 \\
8 & 7 & 5
\end{bmatrix}
$$

- Reducing **axis 0** combines the students within each quiz. The three quiz means are $6$, $7$ and $7$.
- Reducing **axis 1** combines the quizzes within each student. The two student means are both $20/3$.

One mean remains for every position on the axis we kept. The same grouping applies to the other statistics.

## What the mean leaves out

The second and third quizzes have the same mean, but their scores differ in spread. The second quiz has two scores of $7$, so both deviations from its mean are zero. The third has scores $9$ and $5$, with deviations $2$ and $-2$.

**Population standard deviation** squares those deviations, averages them over the whole group and takes the square root. For the third quiz this gives

$$
\sqrt{\frac{2^2+(-2)^2}{2}}=2
$$

The second quiz has standard deviation zero. A group containing just one measurement also has zero spread.

## Keeping the summaries aligned

For the third quiz the mean, standard deviation, minimum and maximum are $7$, $2$, $5$ and $9$. Those four values belong in the same output column.

Grouping by quiz leaves three such columns, giving shape $(4, 3)$. Grouping by student leaves two, giving shape $(4, 2)$. The four rows keep the same meanings in either case.
