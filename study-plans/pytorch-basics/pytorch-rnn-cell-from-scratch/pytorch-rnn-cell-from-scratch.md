# RNN Cell from Scratch

The word “bank” means something different after “river” than after “savings”. A recurrent model can carry some of that earlier context forward in a **hidden state**. When the next word arrives, the model combines its current input with the state left by earlier words.

## One time step, two sources of information

The input vector describes what the model is seeing now. The previous hidden state summarizes what the model has seen so far. Their widths need not match. An input could contain three features while the hidden state has room for two numbers.

The input weights map the three features to two contributions. The recurrent weights map the two old state values to another two contributions. Both results now describe the same two hidden units, so each unit can combine its share of the new input and the old context.

A recurrent weight matrix can mix different units. The first new state value can depend on both old state values. Repeating the cell across time reuses those weights, even as the state itself changes.

## Why both biases matter

Each of the two contributions includes a bias. A zero previous state removes the contribution from the recurrent weights, but the recurrent bias remains. Even if the current input is also zero, the new state can be nonzero.

For a single hidden unit, suppose the input contributes 0.8 and the previous state contributes −0.3, including their respective biases. The combined signal is 0.5, giving

$$
\tanh(0.5) \approx 0.462
$$

The location of the nonlinearity matters. Applying it to the two contributions separately would produce a different number because tanh does not distribute over addition.

## How tanh shapes the memory

Near zero, tanh passes small changes through almost unchanged. Farther from zero, it flattens toward −1 or 1. Two large positive signals can therefore produce nearly identical hidden values even if their original sizes differ considerably.

This keeps the hidden values bounded, but it can also make the state less sensitive to new information when a unit is already near an extreme.

## A batch is a set of independent histories

Two sequences can receive the same current input and produce different states because they arrived with different histories. Row 0 and row 1 are separate sequences at the same instant. Each keeps its own context while using the same weights and biases. The returned row for each sequence can become its previous state at the next time step.