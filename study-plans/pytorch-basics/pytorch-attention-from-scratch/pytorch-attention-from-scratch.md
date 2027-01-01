# Attention Mechanism from Scratch

Imagine looking up the price of a train ticket. Your request describes a destination and a time. Each timetable entry has details that help you decide whether it matches, along with information you want to retrieve. Attention gives this distinction a mathematical form.

A **query** describes what a position is looking for. A **key** describes what a position can match. Its **value** carries the information available from that position. Several positions can contribute to one answer.

## What a score measures

A dot product compares a query and a key by multiplying matching coordinates and adding the results. Features with the same sign contribute positively. Opposite signs contribute negatively. The size of each vector matters too, so doubling a key can change the score even though its direction stays the same.

Two queries compared with three keys give six scores arranged in two rows and three columns. Each row describes one request. Each column refers to the same source position across all requests.

## Why width affects the comparison

Suppose the coordinates of queries and keys are independent, centered and have unit variance. Each product then has variance one. Adding $d_k$ such products gives a score with variance $d_k$ and a typical scale of $\sqrt{d_k}$.

For a width of 64 that scale is 8. Large gaps between scores can make softmax concentrate almost all the weight on one position. Dividing by the square root of the width keeps the typical score scale more consistent across widths.

## From scores to shares

Softmax gives each key a nonnegative share of one query’s attention. The shares in a row sum to one. Different queries can place nearly all their weight on the same key because each has its own distribution.

Only differences within the row matter. Adding the same amount to every score multiplies all exponential weights by a common factor, which cancels in the probabilities. This is useful when scores are too large for their exponentials to fit in a float32 number.

## What the output contains

Suppose one query gives two keys weights of 0.75 and 0.25. Their values are $(4,0)$ and $(0,8)$. The output for this query is

$$
0.75(4,0) + 0.25(0,8) = (3,2)
$$

The same pair of weights applies to both coordinates. If the scores were tied, the result would instead be the midpoint $(2,4)$.

This explains the shape of the answer. Each query produces one vector, and that vector has as many coordinates as a value. Keys and values must agree on how many source positions exist. Their feature widths can differ, and separate batch items never share information.