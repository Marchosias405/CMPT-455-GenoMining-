# Predicting hospital readmission among patients with diabetes

**Team GenoMining**

We use information available at discharge to estimate whether a patient will have a recorded hospital readmission within 30 days. The two source CSVs are included in `data/`. After excluding death and hospice discharges, 11,314 of 99,343 encounters had an early readmission. [UCI dataset and license](https://doi.org/10.24432/C5230J)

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

## Run in Google Colab

On this branch choose **Code → Download ZIP**. In a blank CPU Colab notebook, upload it to **Files** as `team.zip`, wait for the upload to finish, then run this cell. After all three notebooks finish, download `verified-run.zip` from **Files** for the executed notebooks, result tables and figures.

```bash
%%bash
set -eu
work=$(mktemp -d)
unzip -q /content/team.zip -d "$work"
cd "$(dirname "$(find "$work" -name requirements.txt -print -quit)")"
python -m pip install -q uv
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python -r requirements.txt
export IPYTHONDIR="$work/ipython" JUPYTER_CONFIG_DIR="$work/jupyter-config"
export MPLBACKEND=module://matplotlib_inline.backend_inline
.venv/bin/python -m ipykernel install --sys-prefix --name python3
.venv/bin/python - <<'PY'
import json, sys
from pathlib import Path
spec = Path(sys.prefix) / "share/jupyter/kernels/python3/kernel.json"
kernel = json.loads(spec.read_text())
# The project kernel uses its own packages and inline plots in Colab.
kernel["argv"].extend([
    "--IPKernelApp.kernel_class=ipykernel.ipkernel.IPythonKernel",
    "--IPKernelApp.extensions=[]",
    "--IPKernelApp.extra_extensions=[]",
])
spec.write_text(json.dumps(kernel))
PY
JUPYTER_PATH="$PWD/.venv/share/jupyter" .venv/bin/jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=7200 notebooks/*.ipynb
zip -q "$work/verified-run.zip" notebooks/*.ipynb outputs/tables/* outputs/figures/*
cp "$work/verified-run.zip" /content/verified-run.zip
echo "All three notebooks finished. Download verified-run.zip from Files."
```

## Run locally in PowerShell

```powershell
git clone --branch rubric-review --single-branch https://github.com/Marchosias405/CMPT-455-GenoMining-.git GenoMining
cd GenoMining
py -3.12 -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
.\.venv\Scripts\python -m ipykernel install --sys-prefix --name python3
.\.venv\Scripts\jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=7200 "notebooks/*.ipynb"
```

## Check the run

The last code cell of notebook 03 should print **PASS**. In the held-out results, raw XGBoost with all 42 inputs should have **average precision 0.2392** and **ROC-AUC 0.6792**. At threshold 0.5, its calibrated version detected **99 of 2,291** early returns. [Test metrics](outputs/tables/05_test_metrics.csv) · [Reference report](reports/Final_Report_Reference.pdf)
