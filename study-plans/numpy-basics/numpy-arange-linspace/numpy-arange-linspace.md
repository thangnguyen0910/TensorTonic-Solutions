# Arange and Linspace

Suppose a sensor records a value at regular times. Sometimes the sensor takes a reading every two seconds. Other times we have room for exactly five readings and want them spread across the entire recording. These two instructions determine different sequences.

## When the gap is fixed

With **arange**, the step gives the distance between consecutive values. Start at $1$ second and take a reading every $2$ seconds while the time is below $9$ seconds.

$$
1,\quad 3,\quad 5,\quad 7
$$

The next time would be $9$, exactly at the excluded stop. Moving the stop to $10$ would admit $9$ without changing any earlier reading. The gap stays fixed and the number of readings can change.

## When the count is fixed

With **linspace**, the count includes both endpoints in this exercise. Five readings from $1$ to $9$ divide the interval into four gaps, because the first reading already occupies the starting position.

$$
\text{gap} = \frac{9-1}{5-1} = 2
$$

The readings are $1, 3, 5, 7, 9$. Asking for only three readings over the same interval gives $1, 5, 9$. Both endpoints stay fixed while the gap changes.

## Why a step can be fractional

A count measures how many positions to create, so it must be a whole number. A step measures distance and can be as small as a fraction of a second.

Many decimal fractions have only approximate representations in binary floating point. A value very close to the stop can therefore be sensitive to rounding. When the number of readings matters, specifying the count directly avoids having to infer it from a decimal step.
