# Transform Pipeline

A color image can be viewed as a grid of pixels or as a stack of color planes. The same red value appears in both views. What changes is how you locate it and what its numerical value means to the model.

## From pixels to planes

In **channel-last** layout, the first two positions in an index identify a row and a column. The last position selects a channel at that pixel. An RGB image two rows high and three columns wide has shape (2, 3, 3). Each pixel carries a red, a green and a blue value.

In **channel-first** layout the same image has shape (3, 2, 3). The first plane contains all six red values in their original spatial order. The second and third planes contain green and blue.

Consider the red value at the top right. It belongs in the top right of the red plane. Simply reading the original values in sequence into a new shape would place neighboring color values from one pixel next to each other in the same plane. A solid gray image can hide this error because all its values look alike.

## Two different changes of scale

An unsigned eight-bit channel uses integers from 0 to 255. On a unit scale, black is 0, the maximum intensity is 1 and an intensity of 128 is about 0.502. The fractional part matters because adjacent intensities should remain distinguishable.

**Normalization** then measures the distance from a reference mean in units of a reference standard deviation. A value at the mean becomes zero. One standard deviation above it becomes 1. Values below the mean become negative, which is expected even though the original image contained only unsigned values.

## Why the channel matters

Suppose two channels both have a scaled intensity of 0.6. The first has mean 0.5 and standard deviation 0.2. The second has mean 0.7 and standard deviation 0.1. Their normalized values are

$$
\frac{0.6-0.5}{0.2}=0.5
\qquad
\frac{0.6-0.7}{0.1}=-1
$$

Every pixel in a plane uses that plane’s reference statistics. They often come from a training dataset, so a single image need not end up with mean zero or standard deviation one. Even a completely uniform image can be normalized because the supplied standard deviations are positive.