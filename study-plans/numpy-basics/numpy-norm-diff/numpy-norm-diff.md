# Normalized Difference

Two sensors report the same quantity on a scale with a lower and an upper limit. We want a difference of one unit to have the same meaning everywhere on that scale. A **normalized difference** reports the gap as a fraction of the usable range.

## What the limits mean

Imagine a dial that can display values from $2$ through $10$. A reading of $13$ goes beyond the dial, so its displayed value stays at $10$. A reading below $2$ stays at $2$. This operation is called **clipping**.

Compare readings $13$ and $6$. After clipping, their distance is $10-6=4$. The full interval has width $10-2=8$, so the gap occupies $4/8=0.5$ of the available range.

## Why the order matters

Two readings of $12$ and $15$ both reach the upper limit. Their displayed gap is zero. Taking their raw difference first would give $3$ and lose the fact that both readings were already past the same limit.

For values inside the range, each normalized position measures the distance from the lower bound divided by the interval width. When we subtract two positions, the shared lower bound cancels. The width still matters because it sets the unit of the result.

## Comparing matching positions

Each reading in one table has a partner at the same row and column in the other. Taking the magnitude of each gap makes the result independent of which table comes first.

A result of $0$ means the clipped readings agree. A result of $1$ means they lie at opposite ends of the interval. The upper bound must exceed the lower one so that the interval has a positive width.
