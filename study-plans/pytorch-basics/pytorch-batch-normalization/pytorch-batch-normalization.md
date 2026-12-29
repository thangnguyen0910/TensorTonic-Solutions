# Batch Normalization

Imagine measuring the same set of people in two ways. One column records height in metres, another records the number of steps taken that day. A difference of one has a very different meaning in each column. **Batch normalization** describes a value relative to the other observations of the same feature in the current batch.

## Read down each column

Consider a small batch $X$ with three samples and two features. Each row describes one sample.

$$
X=\begin{bmatrix}
1 & 10 \\
3 & 30 \\
5 & 50
\end{bmatrix}
$$

The first feature has mean $3$ and the second has mean $30$. Subtracting the corresponding mean from each entry gives the **centered** values.

$$
X-\mu=\begin{bmatrix}
-2 & -20 \\
0 & 0 \\
2 & 20
\end{bmatrix}
$$

The middle sample is exactly average in both features. The last sample is above average in both, but the second feature still has ten times the spread. Centering alone leaves that difference in scale.

## Measure the spread of this batch

Variance is the mean squared distance from the mean. For the first column we have

$$
\sigma_1^2 = \frac{(-2)^2+0^2+2^2}{3}
= \frac{8}{3}.
$$

The denominator is three because we are describing all three values in the current batch. Dividing by two would give a sample variance of $4$, which estimates a wider population’s variance and would produce different normalized values.

The second column’s deviations are ten times as large, so its variance is one hundred times as large. Taking the square root brings the spread back to the units of the original feature.

## Express each entry in units of spread

The first feature’s standard deviation is about $1.633$. The last sample sits $2$ units above its mean, or about $1.225$ standard deviations. For the second feature, the same calculation gives $20/16.33$, also about $1.225$.

With a small stability constant, the normalized batch is approximately

$$
\widehat X \approx
\begin{bmatrix}
-1.225 & -1.225 \\
0 & 0 \\
1.225 & 1.225
\end{bmatrix}.
$$

The two columns now agree to three decimal places because the second was a positive multiple of the first. Features with different patterns across samples will still look different after normalization.

## What happens when a feature never changes

If a column contains only sevens, its mean is seven. Every centered value is zero, and so is its variance. Dividing directly by the standard deviation would give zero divided by zero.

The positive constant $\varepsilon$ goes **inside the square root**. The denominator for this column becomes $\sqrt{\varepsilon}$, so every normalized entry is zero. The same reasoning applies to every column in a batch of one sample.

## Scale and shift give each feature its own range

After normalization each feature has its own scale $\gamma$ and shift $\beta$. With scale $2$ and shift $1$, a normalized value near $1.225$ becomes approximately $3.45$. A value at the mean becomes $1$.

For a constant feature the normalized value is always zero, so the final output is exactly its shift. This is a useful way to check whether the scale and shift were applied in the right order.

The current batch supplies all the statistics for this exercise. Adding a new row can change the normalized output of an existing row because it changes the column mean and variance.