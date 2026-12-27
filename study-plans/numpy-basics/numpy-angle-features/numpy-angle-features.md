# Angle Features

A direction of $1$ degree and a direction of $359$ degrees are only two degrees apart on a compass. Their numerical values look far apart because the scale starts over after a full turn. Trigonometric features describe where an angle lands on a circle.

## Two coordinates for one direction

Imagine a point moving around a circle of radius one, starting at the rightmost point and moving counterclockwise. The **cosine** of the angle gives its horizontal position. The **sine** gives its vertical position.

This exercise measures angles in **radians**. One full turn is $2\pi$ radians. At angle $0$, the point is at $(1, 0)$. After an eighth of a turn, at $\pi/4$, both coordinates are $\sqrt{2}/2$.

Because the point stays on the unit circle, the squared coordinates add to one. For an angle $\theta$,

$$
\sin^2\theta + \cos^2\theta = 1
$$

## What tangent adds

**Tangent** describes the slope of the line from the centre to the point. It is the vertical coordinate divided by the horizontal coordinate. At $\pi/4$ those coordinates are equal, so the slope is $1$. At $-\pi/4$ the vertical coordinate changes sign and the slope becomes $-1$.

Near a quarter turn, the horizontal coordinate approaches zero and the slope becomes very large. The exercise uses angles with finite tangent values.

## Keeping each angle together

For two input angles $0$ and $\pi/4$, the feature rows hold sine, cosine and tangent in that order.

$$
\begin{bmatrix}
0 & \sqrt{2}/2 \\
1 & \sqrt{2}/2 \\
0 & 1
\end{bmatrix}
$$

Reading down one column recovers all three features for the same angle. Reading across a row shows how one feature varies with the original sequence.
