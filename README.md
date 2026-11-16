# text-to-sql-eval

"Can we just ask our database in plain English?"

This project evaluates the capabilities of a text-to-SQL system on a real e-commerce database by asking real business questions with known answers.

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
