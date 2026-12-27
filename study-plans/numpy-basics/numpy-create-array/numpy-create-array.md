# Create Arrays from Lists

A Python list can hold one student's marks. If every student takes the same quizzes, putting those lists together gives us a table. A two-dimensional NumPy array keeps the table's rows and columns together so we can work with all the marks for a quiz at once.

## From one list to a table

Suppose Mira scored $6$, $8.5$ and $9$, while Omar scored $7$, $10$ and $8$. Each inner list holds one student's scores in quiz order. Keeping Mira's list first gives the matrix

$$
\begin{bmatrix}
6 & 8.5 & 9 \\
7 & 10 & 8
\end{bmatrix}
$$

Moving down a column changes the student while keeping the quiz fixed. Moving across a row changes the quiz while keeping the student fixed. Each of these directions is an **axis**.

## Reading the shape

The **shape** records the length of each axis in order. Our table has shape $(2, 3)$ because there are two students and three quizzes. The six values alone cannot tell us that order. A table of shape $(3, 2)$ also holds six values, but each row would have just two entries.

A single student still has a row. A table with one row of three scores has shape $(1, 3)$, while a flat list of three scores gives a vector of shape $(3,)$. The vector has only one axis.

Each row needs the same number of entries. If Omar has only two scores, there is no value for the third quiz in his row. Filling that space with zero would assign him a score he never received.

## How an array stores a score

All entries in a numeric array share a **data type**, often called the **dtype**. An integer type stores whole numbers, so it would lose the half mark in $8.5$. A floating-point type can represent both $8.5$ and $10$.

In **float64**, each value occupies 64 bits, or eight bytes. Even if every mark happens to be a whole number, the same type can hold a fractional score later. The shape still tells us where each mark belongs.
