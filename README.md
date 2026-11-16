# text-to-sql-eval

Measures how often a text-to-SQL system returns a wrong result that looks plausible. 50 business questions about a real e-commerce database; each result is checked against a hand-written, verified query.

## Buckets

Every answer is scored by its result, not by its SQL text:

| Bucket | What it looks like |
|---|---|
| Correct | The right result |
| Visible failure | An error, an empty result, or obvious nonsense |
| **Silent wrong answer** | A plausible result that is wrong |

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100k real, anonymised orders from 2016 to 2018. Thanks to Olist for releasing this dataset.

The dataset is licensed [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). It is not stored in this repository; download it from Kaggle.
