# Boolean Masking

Suppose a station records three temperatures each day. We might want to flag individual readings above a limit, find days when the limit was crossed at least once, or find days when it was exceeded all day. These questions use the same comparison at different levels.

## One decision per reading

A **mask** records whether a condition holds at each position. For a threshold of $5$, consider these four days.

$$
\begin{bmatrix}
2 & 5 & 4 \\
7 & 3 & 6 \\
8 & 9 & 6 \\
5 & 7 & 8
\end{bmatrix}
$$

The comparison is strictly greater than $5$. Writing a match as $1$ and a nonmatch as $0$ gives the element mask.

$$
\begin{bmatrix}
0 & 0 & 0 \\
1 & 0 & 1 \\
1 & 1 & 1 \\
0 & 1 & 1
\end{bmatrix}
$$

The last day starts with a reading exactly at the threshold, so the first entry of its mask is zero.

## One decision per day

For **any**, a single match is enough. For **all**, every reading must match. Counting the matches in each row makes the distinction visible.

- The first day has zero matches and fails both checks.
- The second and fourth days each have two matches. Both pass the any check and fail the all check.
- The third day has three matches and passes both checks.

Each check produces four decisions, one per day. A decision applies across all three columns of its row.

## Keeping the readings aligned

The any layer keeps the whole second row, including the reading of $3$. That value belongs to a day that passed, even though it fell below the threshold itself.

$$
\begin{bmatrix}
0 & 0 & 0 \\
7 & 3 & 6 \\
8 & 9 & 6 \\
5 & 7 & 8
\end{bmatrix}
$$

In the all layer, only the third day keeps its readings. The other days still occupy their original rows, filled with zeros. Deleting those days would move the third day into the first position and break the alignment between layers.

The element mask and the two layers of readings each have shape $(4, 3)$. Stacking them in that order adds a leading axis and gives shape $(3, 4, 3)$. A position in any layer still refers to the same day and reading.
