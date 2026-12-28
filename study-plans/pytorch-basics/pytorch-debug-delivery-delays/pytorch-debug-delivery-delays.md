# Reading a table of delays

A restaurant promises a delivery in 25 minutes. An order that arrives in 21 minutes is four minutes early. Another that arrives in 29 minutes is four minutes late. Both are four minutes away from the promise, but only one customer waited longer than expected.

## Keeping the direction of a difference

A signed difference tells us which side of the promise an order falls on. The two differences here are $-4$ and $4$. Taking the distance from zero makes those values indistinguishable. A delay report needs to keep the positive part of the difference.

## Which values belong together

A table with two restaurants and three orders per restaurant has six entries. Each promise belongs to three of them. If the first restaurant changes its promise, only its three delays should be affected.

**Broadcasting** lets one value participate in several comparisons. PyTorch decides which comparisons to make by matching dimensions from the right. It has no information about what a restaurant or an order means.

When the table is square, a promise for every row and a promise for every column both fit. Checking the output shape alone cannot distinguish them. Changing just one promise makes the difference visible.