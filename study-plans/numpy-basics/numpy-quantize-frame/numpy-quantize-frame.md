# Quantize and Frame

A measurement can be reported at several levels of precision. A lab may record the nearest tenth of a degree while also keeping the whole numbers immediately below and above each reading. These summaries answer different questions, especially for negative values.

## Choosing the nearest value

**Quantization** restricts a measurement to a set of allowed values. At one decimal place those values are tenths. The two neighbours of $2.25$ are $2.2$ and $2.3$. Both are equally close.

For an exact tie, NumPy rounds to the neighbour whose last retained digit is even. That makes $2.25$ round to $2.2$. At zero decimal places, $1.5$ and $2.5$ both round to $2$ for the same reason.

Decimal fractions can be approximate in floating-point storage. A displayed value that looks halfway between two choices may be slightly closer to one of them. The tie rule applies when the rounding calculation reaches an exact halfway point.

## Reading the number line below zero

The **floor** is the greatest integer at or below the reading. The **ceiling** is the smallest integer at or above it. For a reading of $-1.2$, the neighbouring integers are

$$
-2 < -1.2 < -1
$$

The floor is $-2$ and the ceiling is $-1$. Dropping the fractional part would give $-1$ and would miss the lower neighbour.

All three summaries describe the original measurement. At one decimal place, $4.02$ rounds to $4.0$, but its original ceiling is $5$. Taking the ceiling after rounding would lose that distinction.

## Framing each layer

A **frame** adds a border of zeros around the measurements. A single row containing two readings, rounded to $[2.2, -1.2]$, looks like this with a border one cell wide.

$$
\begin{bmatrix}
0 & 0 & 0 & 0 \\
0 & 2.2 & -1.2 & 0 \\
0 & 0 & 0 & 0
\end{bmatrix}
$$

A border of width $p$ adds $p$ rows above and below, plus $p$ columns on each side. The one-by-two layer became three-by-four. The three layers still represent nearest, floor and ceiling, so the complete shape in this example is $(3, 3, 4)$.
