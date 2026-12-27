# Column Scaling

A table may store distances in kilometres in one column and durations in minutes in another. To express the same trips in metres and seconds, each column needs its own conversion factor. **Column scaling** repeats that factor for every observation.

## Converting one feature at a time

Suppose two trips cover $1.2$ and $0.8$ kilometres and take $5$ and $3$ minutes respectively. The rows represent trips.

$$
\begin{bmatrix}
1.2 & 5 \\
0.8 & 3
\end{bmatrix}
$$

Each kilometre contains $1000$ metres, and each minute contains $60$ seconds. The first trip covers $1.2 \times 1000 = 1200$ metres in $5 \times 60 = 300$ seconds. The same conversions apply to the second trip.

$$
\begin{bmatrix}
1200 & 300 \\
800 & 180
\end{bmatrix}
$$

## Why a single row of weights works

The last axis of a matrix runs across its columns. Broadcasting lines up a vector of length two with that axis, so the first weight always belongs to distance and the second always belongs to time.

If another trip is added, the table grows to shape $(3, 2)$. The two conversion factors still cover every feature because the column count has stayed the same.

## Keeping the weights in order

Swapping the columns without swapping their weights would multiply minutes by $1000$. The result would have the right shape and the wrong units. Checking one entry in each column is a quick way to catch that mistake.
