# Balanced DataLoader

Imagine a training set of 100 inspection photos. Eighty show intact parts and twenty show defects. Shuffling the photos changes their order, but a full pass still shows the model four times as many intact parts as defective ones.

A **weighted sampler** changes how likely each photo is to appear. We want the model to see both classes equally often on average, while keeping every photo with its original label.

## A weight belongs to a row

Suppose each intact photo gets weight $1/80$ and each defective photo gets weight $1/20$. A particular defective photo now carries four times the weight of a particular intact photo.

To find the chance of drawing a class, add the weights of all its members. The two totals are

$$
80 \times \frac{1}{80} = 1
\qquad
20 \times \frac{1}{20} = 1
$$

The total weight across all photos is two. Each class therefore has probability one half. An individual defective photo has probability $1/40$, while a particular intact photo has probability $1/160$.

These probabilities also explain why the sampler accepts weights that do not sum to one. It uses each row’s share of the total. The exercise asks for the original inverse counts so the weights themselves can be checked.

## Why replacement matters

After a photo is drawn, sampling **with replacement** leaves it available for the next draw. A single defective photo might appear several times in an epoch, and some intact photos may never appear. An epoch of 100 draws still contains 100 samples.

Without replacement, drawing 100 times from 100 photos would eventually select every photo exactly once. The weights could change which class appeared earlier, but the final counts would return to 80 and 20.

## Balanced does not mean a fixed quota

With equally likely classes, a batch of eight has an expected count of four defective photos. Five defective photos and three intact ones are also a perfectly reasonable result. Even a complete epoch can depart from a fifty-fifty split.

The same reasoning extends to more classes. If the only labels are 2, 5 and 9, each of those three classes gets one third of the sampling probability. The missing numbers represent no photos and contribute no weight.

## What changes for the model

Drawing more examples of a rare class gives it more influence on the updates. Repeating an image cannot create new examples of how a defect might look. The model can still overfit the small set of defective parts. A separate validation set with the original frequencies helps reveal how the model behaves on a typical production batch.