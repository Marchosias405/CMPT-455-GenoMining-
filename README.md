# Predicting hospital readmission among patients with diabetes

**Team GenoMining**

We use information available at discharge to estimate whether a patient will have a recorded hospital readmission within 30 days. The two source CSVs are included in `data/`. After excluding death and hospice discharges, 11,314 of 99,343 encounters had an early readmission. [UCI dataset and license](https://doi.org/10.24432/C5230J)

## Run and test in Google Colab

1. [Download the rubric-review ZIP](https://github.com/Marchosias405/CMPT-455-GenoMining-/archive/refs/heads/rubric-review.zip). Keep it zipped. It includes the dataset.
2. Open a [blank Google Colab notebook](https://colab.research.google.com/#create=true) and keep the default CPU runtime.
3. Copy the entire cell below, paste it into the first code cell, and press **Shift+Enter**. When **Choose Files** appears, select the ZIP from step 1. Allow roughly **10–30 minutes** for all three notebooks.

```python
from google.colab import files
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import io
import subprocess

uploaded = files.upload()
assert len(uploaded) == 1, "Choose the single rubric-review ZIP from step 1."
with TemporaryDirectory() as folder:
    with ZipFile(io.BytesIO(next(iter(uploaded.values())))) as project:
        project.extractall(folder)
    runner = next(Path(folder).rglob("scripts/run_colab.sh"), None)
    assert runner, "Download the latest rubric-review ZIP from step 1 and try again."
    subprocess.run(["bash", str(runner)], check=True)

files.download("/content/verified-run.zip")
```

**Success:** Look for `PASS — all three notebooks ran and the report checks passed.` Colab downloads `verified-run.zip` with the executed notebooks, tables and figures. You can also download it from the **Files** sidebar. The [run script](scripts/run_colab.sh) checks the report’s logistic regression AP (0.2221), XGBoost AP (0.2392), ROC-AUC (0.6792) and calibrated detections (99 of 2,291 at threshold 0.5). [Reference report](reports/Final_Report_Reference.pdf)

## What the notebooks do

| Run in order | Purpose |
|---|---|
| [01 · Data preparation](notebooks/01_eda_preprocessing.ipynb) | Check the data, split by patient, explore distributions and rank features. |
| [02 · Clusters and outliers](notebooks/02_clustering_outliers.ipynb) | Compare three clustering methods and three outlier detectors using scores, plots and encounter profiles. |
| [03 · Classification](notebooks/03_classification.ipynb) | Tune logistic regression, random forest and XGBoost with five-fold grouped cross-validation. Compare all inputs with the top 20, calibrate probabilities and evaluate on held-out patients. |

## Team contributions

| Member | Assigned clustering method | Assigned outlier detector | Assigned classifier | Code contributions |
|---|---|---|---|---|
| Simon Doan | MiniBatch K-Means | Isolation Forest | Logistic regression | Implemented the clustering, outlier and classifier comparisons, grouped folds and feature selection. |
| Ertugrul Yurtseven | BIRCH | Local Outlier Factor | Random forest | Implemented the held-out test evaluation, now in notebook 03. |
| Kazi Boni Amin | Diagonal Gaussian mixture | Elliptic Envelope | XGBoost | Contributed the initial EDA and preprocessing files, integrated the final three notebooks and documented the Colab run. |

## Run locally in PowerShell

```powershell
git clone --branch rubric-review --single-branch https://github.com/Marchosias405/CMPT-455-GenoMining-.git GenoMining
cd GenoMining
py -3.12 -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
.\.venv\Scripts\python -m ipykernel install --sys-prefix --name python3
.\.venv\Scripts\jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=7200 "notebooks/*.ipynb"
```
