# Softmax from Scratch

A classifier gives an image a score of 3 for cat. How confident is it? If the dog score is 2, the model has a preference. If the dog score is 10, the same cat score looks much less promising. A **logit** is a raw score whose meaning depends on the alternatives.

## How scores share probability

For mutually exclusive classes, the probabilities for one sample should add up to one. Dividing the scores by their sum would be risky. A negative score could give a negative probability, and the scores could even sum to zero.

Softmax gives each score a positive weight through the exponential function. A class receives its share of the total weight. This preserves the ordering of scores, and equal scores receive equal shares. With four tied classes each gets a quarter. With just one class its probability is one, whatever its score.

## Why a gap of one matters

Consider two classes with scores $a$ and $b$. Their probabilities share a denominator, so their ratio simplifies to

$$
\frac{p_a}{p_b} = \frac{e^a}{e^b} = e^{a-b}
$$

A lead of one point gives the higher class about 2.72 times as much probability as the lower class. A lead of two points increases that ratio to about 7.39. This explains why a small change in a score can noticeably sharpen the distribution.

## Large scores and limited precision

The pairs $(2,3)$ and $(1002,1003)$ have identical gaps. Adding a constant to every score multiplies every exponential by the same factor, which cancels when the weights become shares.

A computer has a limited range of numbers. In float32, the exponential of 1003 overflows, while the exponential of a very negative score can round to zero. If all the weights round to zero, the denominator vanishes.

The freedom to shift the scores gives us a safer scale. A row whose largest score is zero has a largest exponential of one. Even if some tiny weights vanish, the total stays positive and finite.

## One distribution per sample

A batch is a collection of separate classification questions. Adding a second image should leave the first image's probabilities unchanged. Even the choice of a safe numerical scale belongs to each row, since two images can have scores thousands of points apart.