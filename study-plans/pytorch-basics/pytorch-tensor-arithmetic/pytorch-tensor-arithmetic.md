# Tensor Operations

Two tensors can have exactly the same shape and still give very different results depending on how you combine them. The key question is which input values contribute to a single position in the output.

## Working one position at a time

An **element-wise operation** pairs values at matching positions. Consider two vectors $x$ and $y$ with three elements each.

$$
x = [2, 3, 4] \qquad y = [3, 1, 2]
$$

Start with the first pair, $2$ and $3$. The operation determines what happens to that pair. The same rule then applies to the remaining positions.

- **Addition** gives $2 + 3 = 5$ at the first position. The result is $[5, 4, 6]$.
- **Multiplication** gives $2 \times 3 = 6$. The result is $[6, 3, 8]$.
- **Power** uses the first number as the base and the second as the exponent. The three powers are $2^3$, $3^1$ and $4^2$, giving $[8, 3, 16]$.
- **Maximum** keeps the larger number in each pair. The result is $[3, 3, 4]$. Finding the largest number across the entire vector would give just one value.

## Two ways to multiply matrices

Consider the same two matrices for both kinds of multiplication.

$$
x = \begin{bmatrix} 2 & 1 \\ 3 & 4 \end{bmatrix}
\qquad
y = \begin{bmatrix} 5 & 2 \\ 1 & 3 \end{bmatrix}
$$

**Element-wise multiplication** pairs the top-left entries, so the first value is $2 \times 5 = 10$. Each output uses exactly one number from each matrix.

$$
\begin{bmatrix} 10 & 2 \\ 3 & 12 \end{bmatrix}
$$

**Matrix multiplication** combines a row of $x$ with a column of $y$. For the top-left entry, take the first row $[2, 1]$ and the first column of $y$, whose entries are $5$ and $1$. Multiply the pairs and add the products. This sum is called a **dot product**.

$$
2 \times 5 + 1 \times 1 = 11
$$

For the next entry, keep the first row and move to the second column. That gives $2 \times 2 + 1 \times 3 = 7$. Repeating the process for the second row completes the matrix.

$$
\begin{bmatrix} 11 & 7 \\ 19 & 18 \end{bmatrix}
$$

Each row must have as many entries as the column it meets. A matrix of shape $(2, 3)$ can multiply one of shape $(3, 4)$ because each pair contains three entries on each side. The two rows and four columns give an output of shape $(2, 4)$.

## Pairing different shapes

Imagine a batch of two examples with three features each. To add the same three adjustments to every example, you only need one vector of adjustments. **Broadcasting** lets each row use that vector.

$$
\begin{bmatrix} 1 & 2 & 3 \\ 4 & 5 & 6 \end{bmatrix}
+ [1, 0, 2]
=
\begin{bmatrix} 2 & 2 & 5 \\ 5 & 5 & 8 \end{bmatrix}
$$

Compare the shapes from right to left. Two sizes are compatible when they match or one of them is $1$. A missing leading axis counts as size $1$. Here the vector's shape $(3,)$ lines up with $(2, 3)$ as if it were $(1, 3)$, so both rows use the same three values.

Both inputs can expand. A column of shape $(2, 1)$ supplies one value per row, and a row of shape $(1, 3)$ supplies one value per column. Adding them gives all six pairings.

$$
\begin{bmatrix} 1 \\ 4 \end{bmatrix}
+ \begin{bmatrix} 2 & 3 & 5 \end{bmatrix}
=
\begin{bmatrix} 3 & 4 & 6 \\ 6 & 7 & 9 \end{bmatrix}
$$

## How a neural network uses both rules

A linear layer multiplies a batch of inputs by a weight matrix. Each output combines several input features through a dot product. The layer then adds one bias value per output feature. Broadcasting reuses those bias values across the batch.