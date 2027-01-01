# Learning Rate Warmup Scheduler

A model’s first few gradients come from parameters that have barely adapted to the data. A large early update can move them a long way before the model has seen many batches. **Warmup** starts with smaller updates and gradually brings the learning rate up to its target.

This exercise counts optimizer updates. If an epoch contains 20 batches and each batch gives one update, a warmup lasting 10 steps ends halfway through the first epoch.

## A ramp with a positive first step

Picture a target learning rate of 0.12 and a warmup of four steps. Four equal increases divide the target into increments of 0.03. The rates used on steps 0 through 3 are

$$
0.03,\quad 0.06,\quad 0.09,\quad 0.12
$$

The first update already has a positive learning rate. Starting at zero would spend one of the four updates without moving the parameters and shift the whole ramp down by one increment.

## Why the peak appears twice

Warmup counts how many increases have taken place, including the current step. Cosine decay measures the distance from the start of its own phase. At the first cosine step, that distance is zero.

In the four-step example, step 3 finishes the ramp at 0.12. Step 4 begins the cosine phase at the same rate. The repeated peak follows from the two different ways the phases measure progress.

If there is no warmup, the cosine phase starts at step 0. There is then only one starting peak.

## The shape of a cosine

Over half a cycle, cosine moves from 1 through 0 to −1. Shifting and scaling that curve produces a multiplier that falls from 1 to 0. Halfway through the decay interval the multiplier is one half.

The curve changes slowly near either end and most rapidly near the middle. That gives a gradual transition away from the peak and progressively smaller changes near the end of training.

## What happens at the final index?

With eight total steps and four warmup steps, the cosine phase uses indices 4, 5, 6 and 7. Those points are zero, one quarter, one half and three quarters of the way through the decay interval.

The curve would reach zero at index 8, after all eight updates have been used. A long schedule can therefore end with a rate so small that a rounded display shows zero. At the opposite extreme, if only one step remains for decay, it is the first cosine step and still uses the full base rate.