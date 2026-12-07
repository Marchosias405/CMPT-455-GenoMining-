# Predicting hospital readmission among patients with diabetes

**CMPT 455 · Team GenoMining** — Simon Doan, Ertugrul Yurtseven and Kazi Boni Amin

The `colab-runnable` branch lets you open each of the three notebooks separately in Google Colab to explore recorded readmission in under 30 days. For the final submission, verified Colab run and team-approved contributions, see [the submission README](https://github.com/Marchosias405/CMPT-455-GenoMining-/blob/main/README.md) and [contributor table](https://github.com/Marchosias405/CMPT-455-GenoMining-/blob/main/README.md#team-contributions).

## Run this branch in Google Colab

1. Open [01 · Data preparation and EDA](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/01_data_preparation_eda.ipynb) and choose **Runtime → Run all** on a CPU runtime. Notebook 01 downloads the raw CSV from the [Kaggle mirror](https://www.kaggle.com/datasets/brandao/diabetes), checks its SHA-256 hash and writes `data/processed/cohort.csv`. In the **Files** sidebar, download that cohort for the next two notebooks.
2. Open [02 · Clustering and outliers](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/02_clustering_outliers.ipynb), then [03 · Training and evaluation](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/03_training_evaluation.ipynb). In each fresh runtime, run the cell below **before** choosing **Runtime → Run all**. Select the `cohort.csv` saved in step 1. If `data/processed/cohort.csv` already exists in the runtime, skip the upload.

```python
from pathlib import Path
from google.colab import files

cohort = Path("data/processed/cohort.csv")
if not cohort.is_file():
    cohort.parent.mkdir(parents=True, exist_ok=True)
    uploaded = files.upload()
    assert len(uploaded) == 1, "Select the cohort CSV saved by notebook 01."
    cohort.write_bytes(next(iter(uploaded.values())))
```

3. Inspect the plots in each notebook and the CSVs under `outputs/tables/` in its **Files** sidebar. Download any outputs you want to keep before the runtime closes.

For local Jupyter, [download this branch](https://github.com/Marchosias405/CMPT-455-GenoMining-/archive/refs/heads/colab-runnable.zip), extract it, then run `python -m pip install -r requirements.txt` and `python -m notebook` in the project folder with Python 3.12. Run 01, 02 and 03 in order. Notebook 01 fetches the Kaggle CSV on each run, including locally.

## Methods and results

- The UCI dataset contains 101,766 encounters from 71,518 patients. After excluding death and hospice discharges, 99,343 encounters remain. The target is a recorded readmission in under 30 days (`<30`). [UCI dataset](https://doi.org/10.24432/C5230J) · [CC BY 4.0 license](https://creativecommons.org/licenses/by/4.0/)
- Each patient stays in one partition. With seed 459, the development, calibration and test sets contain **59,670**, **19,746** and **19,927** encounters, respectively. [Split summary](outputs/tables/03_split_summary.csv)
- Notebook 02 compares three clustering methods and three outlier detectors on development data. It keeps flagged encounters for classification. [Clustering results](outputs/tables/02_clustering_comparison.csv) · [Outlier results](outputs/tables/02_outlier_comparison.csv)
- Notebook 03 compares all eligible inputs with the top 20 by mutual information. It fits preprocessing and feature selection inside each of five patient-grouped training folds, selects settings by average precision (AP), and fits sigmoid calibration on separate patients. [Model comparisons](outputs/tables/03_feature_tuning_comparison.csv)

**Check your run.** In notebook 03’s regenerated [test metrics](outputs/tables/03_test_metrics.csv), find `xgboost__all` with `stage=selected`. The `raw` row rounds to **0.2392 AP** and **0.6792 ROC-AUC**. At threshold 0.5, the `sigmoid` row has **99 true positives** and **2,192 false negatives**. These are held-out results for this historical dataset.
