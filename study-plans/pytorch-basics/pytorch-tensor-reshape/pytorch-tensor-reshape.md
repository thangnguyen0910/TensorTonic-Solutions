# Tensor Shape Manipulation

Imagine a sensor that takes two readings each day for three days. We can store all six readings in a matrix, with one row per day and one column for each time of day.

$$
x = \begin{bmatrix}
8 & 12 \\
9 & 14 \\
7 & 11
\end{bmatrix}
$$

The **shape** is $(3, 2)$. The same readings can form a single sequence or a table with one row per time of day. The difference is how we arrange the values.

## Flatten follows the order of the rows

To put the readings in chronological order, read the first row from left to right, then the second, then the third. This is called **row-major order**.

$$
[8,\ 12,\ 9,\ 14,\ 7,\ 11]
$$

The result has shape $(6,)$ because a single axis now holds all $3 \times 2 = 6$ readings. The comma in $(6,)$ marks a shape with one dimension. A row matrix of shape $(1, 6)$ would still have two dimensions.

For a three-dimensional tensor, imagine a stack of tables. Finish each table in row-major order before moving to the next. The number of elements stays the same.

## Squeeze removes axes of size one

Suppose the sensor records one reading per day instead of two. The table now has shape $(3, 1)$. Once you pick a day, there is only one possible column.

$$
\begin{bmatrix} 8 \\ 9 \\ 7 \end{bmatrix}
\quad\longrightarrow\quad [8,\ 9,\ 7]
$$

An axis of size one is called a **singleton dimension**. Removing it leaves the readings in their original order. The size of an axis determines whether it disappears, regardless of the numbers stored in the tensor.

- A shape of $(1, 3, 1)$ becomes $(3,)$ because the first and last axes both have size one.
- A shape of $(2, 1, 3)$ becomes $(2, 3)$ because only the middle axis has size one.
- The original $(3, 2)$ matrix stays unchanged because neither axis has size one.

## One value can have several shapes

Consider a single reading stored in a tensor of shape $(1, 1, 1)$. Flattening keeps one axis, giving a vector of shape $(1,)$. Squeezing removes all three axes, giving a **scalar tensor** of shape $()$.

Both results contain one value. A scalar tensor still has a data type and can participate in tensor operations, even though it has no axes.

## Transpose swaps the roles of the axes

Return to the original table. To compare the morning readings across all three days, turn the first column into the first row. The second column becomes the second row.

$$
\begin{bmatrix}
8 & 12 \\
9 & 14 \\
7 & 11
\end{bmatrix}
\quad\longrightarrow\quad
\begin{bmatrix}
8 & 9 & 7 \\
12 & 14 & 11
\end{bmatrix}
$$

The shape changes from $(3, 2)$ to $(2, 3)$. Follow the reading $12$ from the first row and second column to the second row and first column. Every entry swaps its row and column positions this way.

Regrouping the flattened sequence into rows of three would give $[8, 12, 9]$ as the first row. A transpose gives $[8, 9, 7]$ because it collects the readings from the same time of day.

## Where these operations appear in neural networks

An image classifier can flatten a grid of features into a vector. A model that predicts one score per image might produce a column of scores with shape $(n, 1)$ for $n$ images. When $n$ is greater than one, squeezing gives a vector of shape $(n,)$. With just one image, both axes disappear. This is why the batch size matters when removing axes.