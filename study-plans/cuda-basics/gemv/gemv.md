# Matrix-Vector Multiply (GEMV)

A **matrix-vector product** gives one number for each row of a matrix. In a neural network, each row of a weight matrix can represent one neuron. Multiplying the matrix by an input vector gives the weighted sum for every neuron before any bias or activation is applied.

## Why the output length can change

A matrix with $M$ rows and $N$ columns needs an input vector of length $N$. Each row contains one weight for each input feature. The number of rows determines how many weighted sums the operation produces.

$$
A=\begin{bmatrix}2&-1&3\\0&4&1\end{bmatrix}
$$

$$
x=\begin{bmatrix}1\\2\\-1\end{bmatrix}
$$

The matrix has two rows and three columns. Three input values therefore produce two output values.

## How each feature contributes

Each output is the **dot product** of one row with the same input vector. The entries in the table are the contributions after multiplying each feature by its weight.

| Row | First feature | Second feature | Third feature | Total |
|---|---|---|---|---|
| 0 | 2 | −2 | −3 | −3 |
| 1 | 0 | 8 | −1 | 7 |

The first feature has no effect on the second row because its weight there is zero. The third feature contributes a negative value to both rows.

$$
Ax=\begin{bmatrix}-3\\7\end{bmatrix}
$$

Matrix multiplication extends this idea to several input vectors arranged as columns. Each column of the result corresponds to one matrix-vector product.

## How the GPU reads the rows

The supplied launch assigns one thread to each output row. The two threads in the example use different rows of the matrix and share the same input vector. Each thread can finish its own sum independently.

The matrix is stored one row at a time. Within a row, the three weights occupy consecutive positions. Across rows, the first weights occupy positions 0 and 3.

For a wider matrix, that gap grows to $N$ elements. This distinction matters for memory access. A single thread can read consecutive weights over time while neighboring threads reading the same feature access widely separated addresses.