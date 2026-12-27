# Sort and Argsort

Suppose three models finished a training run with different losses. Sorting the losses shows which value was smallest. To find the model that produced it, we also need the **original position** of that loss. An argsort records those positions in sorted order.

## Following a value back to its source

Consider the losses $[0.7, 0.9, 0.2]$ at positions $0, 1, 2$. The smallest loss came from position $2$, followed by position $0$ and then position $1$.

$$
\begin{aligned}
\text{Values} &\quad [0.2, 0.7, 0.9] \\
\text{Positions} &\quad [2, 0, 1]
\end{aligned}
$$

The first position in the result tells us where to look in the original row. Following the sequence $2, 0, 1$ through the original losses must reproduce the sorted values.

There is a related question that gives a different answer. Where did the original first model finish? Its loss of $0.7$ ended up in the middle, at sorted position $1$. A rank maps an original item to its destination. An argsort maps a destination back to its source.

## Sorting within a table

Now let each row represent a different training run.

$$
\begin{bmatrix}
0.7 & 0.9 & 0.2 \\
0.4 & 0.6 & 0.8
\end{bmatrix}
$$

Along **axis 1**, each row has its own ordering. The first row needs column positions $[2, 0, 1]$ and the second is already sorted.

Along **axis 0**, the first column contains $0.7$ and $0.4$. Its ascending order comes from row positions $[1, 0]$. In the last column the row order is $[0, 1]$. Moving entire rows together could not satisfy both columns.

## Keeping values paired with positions

The two layers have the same shape as the input. At each sorted position the first layer holds a value, and the second points back to that value along the chosen axis. The values within each group are distinct here, so every source position is unambiguous.
