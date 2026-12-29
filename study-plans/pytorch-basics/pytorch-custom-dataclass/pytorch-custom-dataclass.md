# Custom Dataset Class

A table often stores several things together. A row might contain a home’s floor area, its sale price and its age. To train a price predictor, the area and age belong in the input, while the price is the answer the model should learn to predict.

## One index identifies one sample

A **map-style dataset** gives each sample an address. In a table with four rows, indices 0 through 3 identify those rows. Looking up index 2 should retrieve the third home and its own price, even if the previous lookup was for a different row.

That stability matters when a data loader shuffles the order. It can ask for rows 3, 0 and 2 and still receive the correct feature and label pairs. The dataset describes what a sample contains. The loader decides which samples appear together.

## The position of the label matters

Imagine a row containing 80, 250 and 12, with the price in the middle. The feature vector contains 80 and 12 in that order. Swapping them would give the model a different meaning for each feature. Including 250 in the inputs would expose the answer during training, a form of **target leakage**.

A column’s role comes from its position. Two columns can contain the same number, and removing the label should leave the other occurrence untouched. A label can also be fractional, as it might be for a temperature or a price.

## Why a single number has a shape

A scalar and a vector of length one can hold the same value. They differ in the axes available when samples are stacked into a batch.

With three homes and two features per home, the feature batch has shape (3, 2). If each label has shape (1,), stacking the labels gives (3, 1). Scalar labels would give (3,) instead.

That distinction can affect the loss. Comparing predictions of shape (3, 1) with targets of shape (3,) can broadcast them into a grid of nine comparisons. A model meant to compare each home with its own price would also be comparing it with the prices of the other homes. Keeping the single output dimension makes the intended pairing explicit.