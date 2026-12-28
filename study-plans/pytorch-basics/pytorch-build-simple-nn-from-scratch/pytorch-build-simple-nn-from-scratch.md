# Simple Neural Network

Imagine predicting the price of a flat from its size and distance to the nearest station. A flat near a station might command a premium, but beyond walking distance an extra minute may matter less. A **hidden layer** lets the network learn features that respond differently in different parts of the input range.

## Each row is a separate prediction

A **batch** groups several samples so the network can process them together. If we describe two flats with two features each, the input has two rows and two columns. A hidden layer with four units produces four numbers per flat. A final layer with one output produces one price per flat.

$$
(2,2)\ \longrightarrow\ (2,4)\ \longrightarrow\ (2,1)
$$

The number of rows stays fixed because the layers act on each sample separately. The last shape describes a column of two predictions. Keeping that final column dimension makes the output easy to pass to another layer.

## Follow one sample through a smaller network

To see the arithmetic, take a sample $x=[2,1]$ and two hidden units. Each unit gives the input features its own weights and adds a bias. With simple illustrative weights, their scores before activation might be

$$
\begin{aligned}
z_1 &= 2(2) - 1 + 1 = 4 \\
z_2 &= -2 + 1 + 0 = -1.
\end{aligned}
$$

**ReLU** keeps the first score and sets the second to zero. The hidden representation of this sample is now

$$
H = \begin{bmatrix}4 & 0\end{bmatrix}.
$$

A different sample could activate the second unit. That input-dependent choice is what gives the hidden layer its flexibility. Without the bend introduced by ReLU, the two weighted sums and their biases could be combined into one affine transformation.

## The output is a weighted combination

Suppose the output layer gives the two hidden units weights $-0.5$ and $3$, with a bias of $1$. Its prediction is

$$
y = -0.5(4) + 3(0) + 1 = -1.
$$

Even though all hidden activations are nonnegative, the output can be negative. Applying ReLU again would turn this prediction into zero. The exercise asks for the raw prediction, so that sign carries information.

## What the network learns

An input feature is a number supplied by one sample. A **parameter** is a value the model can learn and reuse across samples. Each unit needs one weight per incoming feature and one bias.

For the network with two input features, four hidden units and one output, the parameter counts are

$$
\begin{aligned}
\text{Hidden} &= 4(2+1) = 12 \\
\text{Output} &= 1(4+1) = 5.
\end{aligned}
$$

The same 17 values handle a batch of two or a batch of two hundred. ReLU contributes no learned values. Registering the layers with the model lets an optimizer find their parameters later.

## What stays between batches

When the network is first created, each layer gets its own weights and biases. A **forward pass** uses those values to make predictions for the current batch. Training can then adjust them.

Suppose the first batch teaches the network that flats near a station tend to cost more. The next batch contains different flats, but the same layers carry that adjustment forward. Creating fresh layers for every batch would discard what the network had learned.

## Why the starting values matter

Before training, the weights already have values. A random seed makes the sequence of initial values reproducible. The first layer draws from the start of that sequence, and the second draws from what follows. Changing their creation order can therefore change the predictions even when all the shapes are correct.