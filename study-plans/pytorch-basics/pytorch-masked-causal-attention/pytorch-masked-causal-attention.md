# Masked Causal Attention

A model that predicts the next word can process a whole sentence in parallel during training. Without a visibility rule, an earlier position could read the word it is supposed to predict. **Causal attention** gives each position access to the same history it would have during generation.

## Reading the score table

Rows represent queries and columns represent keys. The first query can see only key 0. The second can see keys 0 and 1. The diagonal is visible because each position already knows its current input.

The table can be rectangular. With three queries and two keys, the visible positions look like this, where 1 means visible and 0 means blocked.

$$
\begin{bmatrix}
1&0\\
1&1\\
1&1
\end{bmatrix}
$$

The last query can use both available keys. With two queries and three keys, neither query can see the third key.

## A blocked score and a zero weight

A score of zero still contributes to softmax because $e^0=1$. A score of negative infinity contributes zero. This distinction matters because all visible positions share the same normalization denominator.

Suppose three scores are equal and only the first two keys are visible. The correct weights are

$$
\left(\tfrac12,\tfrac12,0\right)
$$

Normalizing all three before zeroing the last weight would leave only two thirds of the total weight. The output would shrink even though the visible values had not changed.

## What the output tells you

The first query always copies the first value because it has exactly one visible key. At later positions the result is a weighted average of visible values. Changing a future value cannot affect an earlier output, however large that value is.