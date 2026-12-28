# Custom Linear Layer

A linear layer can turn the same measurements into several different scores. For example, a weather model might use temperature and humidity to predict both energy demand and water use. Each prediction needs its own way of combining those measurements.

## One output uses one row of weights

Take an input with two features, $x=[2,3]$. Suppose the first output uses weights $[1,-2]$ and a bias of $1$. Multiply corresponding features and weights, then sum the products. This sum is the **dot product**. Adding the bias gives

$$
y_1 = 2(1) + 3(-2) + 1 = -3.
$$

The weights determine how strongly each input affects the output. The bias shifts the result by a fixed amount. If both inputs are zero, the output equals the bias. A transformation with this offset is called an **affine transformation**.

## Why the weight matrix is transposed

Suppose we want three scores for each sample. Stack one set of weights per score to form the matrix $W$. The vector $b=[1,0,-1]$ stores the three corresponding biases.

$$
W = \begin{bmatrix}
1 & -2 \\
0 & 2 \\
-1 & 1
\end{bmatrix}
$$

The matrix has three rows because there are three outputs. Its two columns correspond to the two inputs. For a batch, the input matrix $X$ also stores features in columns.

Matrix multiplication pairs a row on the left with a column on the right. Transposing $W$ turns each output’s weights into a column, ready to pair with a sample.

$$
W^{\mathsf T} =
\begin{bmatrix}
1 & 0 & -1 \\
-2 & 2 & 1
\end{bmatrix}
$$

For two samples, the inner dimensions now match. Each of the two input rows produces three scores.

$$
(2,2)\times(2,3)\ \longrightarrow\ (2,3)
$$

## One bias per output, shared across samples

Add a second sample $[0,1]$ to our original sample. The matrix of dot products, before adding any bias, is

$$
\begin{bmatrix}2 & 3 \\ 0 & 1\end{bmatrix}
W^{\mathsf T}
=
\begin{bmatrix}-4 & 6 & 1 \\ -2 & 2 & 1\end{bmatrix}.
$$

**Broadcasting** applies the same bias vector $[1,0,-1]$ to each row. The first column increases by one, the second stays unchanged and the third decreases by one.

$$
Y = \begin{bmatrix}-3 & 6 & 0 \\ -1 & 2 & 0\end{bmatrix}
$$

The top-left entry agrees with the single dot product we calculated earlier. You can check any other entry by selecting its sample row and its output’s weight row.

## What makes the layer learnable

The six weights and three biases belong to the layer and persist between batches. A **registered parameter** is a tensor that the model exposes to an optimizer and includes when saving its learned state. An ordinary tensor can participate in arithmetic without being registered.

The names weight and bias identify which saved values belong in each parameter. Loading new values changes the layer’s predictions while preserving its dimensions. This is why a layer can start with different initial values and still give the same predictions once it receives the same parameters.