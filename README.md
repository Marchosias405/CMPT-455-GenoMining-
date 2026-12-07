# Predicting hospital readmission among patients with diabetes

**CMPT 455 · Team GenoMining** — Simon Doan, Ertugrul Yurtseven and Kazi Boni Amin

The `test` branch contains the earlier three-notebook analysis. It uses information available at discharge to estimate the chance of a recorded readmission in under 30 days. For the final submission, verified Colab run and team-approved contributions, see [the submission README](https://github.com/Marchosias405/CMPT-455-GenoMining-/blob/main/README.md) and [contributor table](https://github.com/Marchosias405/CMPT-455-GenoMining-/blob/main/README.md#team-contributions).

## Run this branch locally

1. [Download the `test` branch ZIP](https://github.com/Marchosias405/CMPT-455-GenoMining-/archive/refs/heads/test.zip), extract it and open a terminal in the folder containing `requirements.txt`. The raw data and processed cohort are included.
2. In a Python 3.12 environment, start Jupyter with these commands.

```bash
python -m pip install -r requirements.txt
python -m notebook
```

3. Choose **Run All** in each notebook, in order. Use the same extracted folder and save each notebook after it finishes.

| Notebook | What to look for |
|---|---|
| [01 · Data preparation and EDA](notebooks/01_data_preparation_eda.ipynb) | Reads `data/diabetic_data.csv` and rebuilds `data/processed/cohort.csv`. |
| [02 · Clustering and outliers](notebooks/02_clustering_outliers.ipynb) | Reads the development cohort and writes the clustering and outlier comparisons. |
| [03 · Training and evaluation](notebooks/03_training_evaluation.ipynb) | Tunes logistic regression, random forest and XGBoost, then writes held-out metrics and figures. |

For a one-cell Google Colab run of the final submission, follow the [Colab instructions on main](https://github.com/Marchosias405/CMPT-455-GenoMining-/blob/main/README.md#run-and-test-in-google-colab).

## Methods and results

- The UCI dataset contains 101,766 encounters from 71,518 patients. After excluding death and hospice discharges, 99,343 encounters remain. The target is a recorded readmission in under 30 days (`<30`). [UCI dataset](https://doi.org/10.24432/C5230J) · [CC BY 4.0 license](https://creativecommons.org/licenses/by/4.0/)
- Each patient stays in one partition. With seed 459, the development, calibration and test sets contain **59,670**, **19,746** and **19,927** encounters, respectively. [Split summary](outputs/tables/03_split_summary.csv)
- Notebook 02 compares three clustering methods and three outlier detectors on development data. It keeps flagged encounters for classification. [Clustering results](outputs/tables/02_clustering_comparison.csv) · [Outlier results](outputs/tables/02_outlier_comparison.csv)
- Notebook 03 compares all eligible inputs with the top 20 by mutual information. It fits preprocessing and feature selection inside each of five patient-grouped training folds, selects settings by average precision (AP), and fits sigmoid calibration on separate patients. [Model comparisons](outputs/tables/03_feature_tuning_comparison.csv)

**Check your run.** In notebook 03’s regenerated [test metrics](outputs/tables/03_test_metrics.csv), find `xgboost__all` with `stage=selected`. The `raw` row rounds to **0.2392 AP** and **0.6792 ROC-AUC**. At threshold 0.5, the `sigmoid` row has **99 true positives** and **2,192 false negatives**. These are held-out results for this historical dataset.
