# Home-Credit-with-SQL

The goal of this project is to predict whether a client will have payment difficulties with a new loan, from their application and their history with other lenders and with Home Credit. The data comes from the [Home Credit Default Risk](https://www.kaggle.com/competitions/home-credit-default-risk) competition on Kaggle, with eight tables and 58 million rows.

The tables are loaded into DuckDB, and SQL checks their keys and cleans the codes for missing data. Each history table is then summarized to one row per client, so the model reads a single table. In Python, a logistic regression and two gradient boosting models are compared with 5-fold cross-validation, and the last one, XGBoost, is tuned with a grid search.

| Model | 5-fold CV AUC | Kaggle private AUC |
|---|---|---|
| Logistic regression | 0.763 | 0.755 |
| HistGradientBoosting | 0.776 | 0.771 |
| XGBoost | 0.779 | 0.777 |

The Kaggle scores come from late submissions, made after the competition closed. The winning team of six people scored 0.806. Their [writeup](https://www.kaggle.com/c/home-credit-default-risk/discussion/64821) describes between 700 and 2,000 features, many of them over time windows, and a stack of more than 90 models. This project adds 27 features built in SQL to the application columns and a single model at a time.

## How to run

Download the CSV files of the competition into `data/` and run `python build_db.py`, which builds the database with the scripts in `sql/` in order. Then run the notebooks.

1. `Extract_and_preparation.ipynb` loads the raw tables and checks their keys and values.
2. `Transform_and_feature_engineering.ipynb` checks the features of each source and the model table.
3. `Home_credit_default_risk.ipynb` fits the logistic regression and the HistGradientBoosting and writes their submission files.
4. `XGBoost_fine_tuning.ipynb` tunes XGBoost, which runs on a GPU or more slowly on CPU, and writes its submission file.
5. `Model_validation.ipynb` checks if the probabilities of XGBoost are true, how well it separates the clients, whether test looks like train, and how it works in each segment.

`bureau_balance` and `POS_CASH_balance` are not used in this version.
