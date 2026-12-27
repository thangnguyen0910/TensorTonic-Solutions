# Normalize Columns

A dataset might record a person's height in centimetres and their commute in minutes. A difference of ten units can be unusual in one column and ordinary in the other. **Standardization** expresses each measurement as a distance from its column's mean, measured in standard deviations.

## Finding the centre of each column

Suppose a small table contains two measurements for each of three people.

$$
\begin{bmatrix}
2 & 10 \\
2 & 16 \\
8 & 16
\end{bmatrix}
$$

The first column has mean $4$ and the second has mean $14$. Subtracting the appropriate mean from each entry gives

$$
\begin{bmatrix}
-2 & -4 \\
-2 & 2 \\
4 & 2
\end{bmatrix}
$$

Each column now sums to zero. A single mean for the whole table would mix measurements that may use entirely different units.

## Measuring a typical distance

Positive and negative deviations cancel when added. Squaring them makes both contribute to the spread. For the first column, the **population variance** is the average squared deviation.

$$
\frac{4+4+16}{3}=8
$$

The **standard deviation** is the square root of the variance, so it has the same units as the original values. Here it is $\sqrt{8}$. We divide by three because all three observations form the population in this exercise. Dividing by two would give the sample estimate and a different scale.

## Reading a standardized value

The original $8$ sits four units above the first column's mean. Its standardized value is $4/\sqrt{8} \approx 1.41$. The two original values of $2$ each become approximately $-0.71$. Negative results are expected whenever a value lies below its column's mean.

Each column contributes one mean and one standard deviation. Broadcasting shares that pair across the rows of its column. The resulting columns have mean zero and population standard deviation one, up to rounding.

A column of identical values would have zero spread. There would be no meaningful standard deviation to divide by, which is why this exercise excludes constant columns.
