# Loss Functions

A model can make several kinds of mistakes. A delivery estimate might be ten minutes late, while a classifier might give the correct destination a probability of only one percent. A **loss function** assigns a number to a mistake so training can measure how much a change in the model helps.

## From individual errors to a mean

For a numerical prediction $p$ and target $t$, the signed error is $a=p-t$. Predictions that are too high have positive errors and predictions that are too low have negative ones. Averaging those errors directly can make two large mistakes cancel.

**Mean squared error** squares each error before taking the mean. Suppose two predictions miss their targets by $-1$ and $3$. Their squared errors are $1$ and $9$.

$$
L_{\mathrm{MSE}} = \frac{1+9}{2}=5
$$

The second sample accounts for nine tenths of the total loss. Doubling an error makes its squared contribution four times as large. That can be useful when large mistakes are especially costly, but a single unusual observation can dominate a batch.

## Huber loss changes how fast the penalty grows

**Huber loss** uses a threshold $\delta$ measured in the same units as the error. For errors within the threshold, the penalty is half the squared error. Beyond the threshold, the penalty grows in a straight line.

Take $\delta=1$. At the threshold the penalty is $0.5$. Beyond it, each extra unit of error adds one unit of loss. An error of magnitude $3$ is two units beyond the threshold, giving a penalty of $2.5$.

| Absolute error | Squared error | Huber loss |
| ---: | ---: | ---: |
| 0 | 0 | 0 |
| 1 | 1 | 0.5 |
| 2 | 4 | 1.5 |
| 3 | 9 | 2.5 |

For the same two errors as before, the mean Huber loss is $(0.5+2.5)/2=1.5$. The slope of the penalty stops growing once the error reaches the threshold. Increasing $\delta$ extends the curved region, so a larger range of errors receives a quadratic penalty.

## Cross-entropy scores the correct class

A classifier produces one raw score, or **logit**, per class. Its target is the index of the correct class. A target of $1$ means the second entry in the row because the class indices start at zero.

To see how the scores compete, consider three logits $[0,\log 2,0]$. Here $\log$ means the natural logarithm. Exponentiating gives positive weights $[1,2,1]$. Divide each by their sum to get probabilities.

$$
[1,2,1]\ \longrightarrow\
\left[\frac14,\frac12,\frac14\right]
$$

For target class $1$, the model has assigned the correct class probability $1/2$. **Cross-entropy** takes the negative logarithm of that probability.

$$
-\log(1/2)=\log 2\approx0.6931
$$

If the correct class were $0$, its probability would be $1/4$ and the loss would rise to about $1.3863$. The model pays a larger penalty when it assigns less probability to the correct class.

## Why score differences matter

Adding the same number to all logits in a row multiplies every exponential by the same factor. That factor cancels when we divide by the total. The rows $[1001,1000]$ and $[1,0]$ therefore give identical probabilities.

Exponentiating the scores in the first row would overflow float32. The second describes the same prediction with much smaller numbers. This equivalence holds separately for each sample, even when different rows have very different score ranges.

There is a risk at the other end of the scale too. Suppose the logits are $[0,-200]$ and the second class is correct. Its probability is so small that float32 rounds it to zero. This is called **underflow**. Taking the negative logarithm of that rounded zero gives infinity, even though the loss is about $200$.

The log probability itself is close to $-200$, which float32 can represent. Working in log space keeps that information. The gap between scores also matters when both are huge. In a two-class problem, equal logits give each class probability $1/2$, so the loss is $\log 2$. For very large equal scores, rounding can erase this small term before the common score cancels.

## Which values enter the average

For MSE and Huber, each prediction and target pair contributes one loss. For cross-entropy, all the class scores in a row work together to produce one loss for that sample. A batch with two samples and ten classes therefore contributes two losses to the final average. The result is one number in all three cases.

Suppose the correct delivery time is 30 minutes. Predictions of 28 and 32 minutes both give a squared error of 4, but one prediction needs to rise and the other needs to fall. A Python float stores only the number 4. A loss tensor computed from predictions that track gradients also keeps a connection to the calculation that produced it. PyTorch follows that connection to work out how each prediction affected the loss.