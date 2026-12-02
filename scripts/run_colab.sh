#!/usr/bin/env bash
# Execute the three notebooks on a Colab CPU and package their checked outputs.
set -euo pipefail
cd "$(dirname "$0")/.."
python -m pip install -q uv
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python -r requirements.txt
export IPYTHONDIR="$PWD/.ipython" JUPYTER_CONFIG_DIR="$PWD/.jupyter-config"
export MPLBACKEND=module://matplotlib_inline.backend_inline
.venv/bin/python -m ipykernel install --sys-prefix --name python3
.venv/bin/python - <<'PY'
import json
import sys
from pathlib import Path

# Keep the isolated kernel from loading extensions supplied by the Colab host.
spec = Path(sys.prefix) / "share/jupyter/kernels/python3/kernel.json"
kernel = json.loads(spec.read_text())
kernel["argv"].extend([
    "--IPKernelApp.kernel_class=ipykernel.ipkernel.IPythonKernel",
    "--IPKernelApp.extensions=[]",
    "--IPKernelApp.extra_extensions=[]",
])
spec.write_text(json.dumps(kernel))
PY

export JUPYTER_PATH="$PWD/.venv/share/jupyter"
for notebook in notebooks/01_eda_preprocessing.ipynb notebooks/02_clustering_outliers.ipynb notebooks/03_classification.ipynb; do
    echo "Running $notebook"
    .venv/bin/jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=7200 "$notebook"
done

.venv/bin/python - <<'PY'
import csv
from pathlib import Path

with Path("outputs/tables/05_test_metrics.csv").open(newline="") as source:
    results = {(r["experiment"], r["calibration"]): r for r in csv.DictReader(source)}
def metric(model, field):
    return round(float(results[model, "raw"][field]), 4)

assert metric("logistic_regression__all", "average_precision") == 0.2221, "Logistic regression AP differs from the report"
assert metric("xgboost__all", "average_precision") == 0.2392, "XGBoost AP differs from the report"
assert metric("xgboost__all", "roc_auc") == 0.6792, "XGBoost ROC-AUC differs from the report"
cal = results["xgboost__all", "sigmoid"]
assert (float(cal["threshold"]), int(cal["tp"]), int(cal["fn"])) == (0.5, 99, 2192), "Calibrated XGBoost counts differ from the report"
PY

zip -q verified-run.zip notebooks/*.ipynb outputs/tables/* outputs/figures/*
cp verified-run.zip /content/verified-run.zip
echo "PASS — all three notebooks ran and the report checks passed."
