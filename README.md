# Hospital readmission among patients with diabetes

Simon Doan, Ertugrul Yurtseven and Kazi Boni Amin · GenoMining

Can information available at discharge identify encounters followed by a recorded return within 30 days? We use the [UCI Diabetes 130-US Hospitals dataset](https://doi.org/10.24432/C5230J) (1999–2008, CC BY 4.0). The two original CSVs are in `data/`. Of 101,766 encounters, 99,343 remained after excluding death and hospice discharges. Of these, 11,314 had an early readmission.

| Run in order | What it does |
|---|---|
| [01 · EDA and preparation](notebooks/01_eda_preprocessing.ipynb) | Verifies the source, defines the outcome, splits by patient, explores missingness and distributions, and writes the cohort. |
| [02 · Clustering and outliers](notebooks/02_clustering_outliers.ipynb) | Compares three clusterers at 3, 5 and 8 groups and three detectors on a shared sample of 12,000. BIRCH achieved the highest sampled silhouette (0.218). All flagged encounters were retained. |
| [03 · Classification](notebooks/03_classification.ipynb) | Trains logistic regression, random forest and XGBoost with all eligible inputs and the top 20. Each training fold fits its own selector and encoder. The selected models pass directly to calibration and held-out evaluation. |

**Results.** XGBoost with all 42 inputs had held-out average precision of 0.2392 against a constant-risk baseline of 0.1150. At a probability threshold of 0.5 its calibrated version detected 99 of 2,291 early returns. Open notebook 03 for the confusion matrices and curves.

## Where to check the grading criteria

| Criterion | Evidence in the saved notebooks |
|---|---|
| Clustering (20) | In 02, compare the MiniBatch K-Means, BIRCH and Gaussian mixture scatter plots and the table of silhouette, Calinski–Harabasz and Davies–Bouldin scores. |
| Outliers (15) | In 02, compare Isolation Forest, Local Outlier Factor and Elliptic Envelope. Each has a plot and utilization profile. The final tables compare readmission rates and pairwise flag overlap. |
| Feature selection (10) | In 01, inspect the mutual-information ranking. In 03, compare all inputs with the fold-specific top 20 using the same patients, average precision and final fit time. |
| Classification (30) | In 03, inspect patient overlap for all five folds, all six model/feature combinations, held-out metrics, confusion matrices and ROC curves. |
| Tuning (15) | In 03, compare each baseline with four randomized configurations. The model comparison shows the winning settings and change in cross-validation average precision. |
| Readability and execution | Each numbered notebook has task headings and saved outputs. Run 01, 02 and 03 in order using either procedure below. |

## Run locally

Open PowerShell in the folder containing this README. Use Python 3.12.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m ipykernel install --sys-prefix --name python3
.\.venv\Scripts\jupyter.exe nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=7200 notebooks/01_eda_preprocessing.ipynb notebooks/02_clustering_outliers.ipynb notebooks/03_classification.ipynb
```

## Run in Google Colab

From this project folder, create a small upload containing the three notebooks, requirements and original CSVs. Paste this into PowerShell, then upload the resulting `team.zip` to the **Files** sidebar of a fresh CPU Colab session.

```powershell
@'
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
with ZipFile("team.zip", "w", ZIP_DEFLATED) as bundle:
    for path in [Path("requirements.txt"), *Path("notebooks").glob("*.ipynb"), *Path("data").glob("*.csv")]:
        bundle.write(path)
'@ | py -3.12 -
```

Paste the cell below into a blank notebook and run it. The environment uses Python 3.12. Allow time for notebook 03 to complete five-fold tuning.
Open the downloaded `executed_notebooks.zip` to see all three notebooks with outputs. The last code cell in 03 prints `PASS`. The project folder in the runtime also contains predictions, metrics and figures under `outputs/`.

```python
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from tempfile import mkdtemp
import subprocess, sys
from google.colab import files

job = Path(mkdtemp(dir='/content'))
with ZipFile('/content/team.zip') as archive:
    archive.extractall(job)
root = next(job.rglob('notebooks/03_classification.ipynb')).parents[1]
subprocess.run([sys.executable, '-m', 'pip', 'install', '-q', 'uv'], check=True)
uv = [sys.executable, '-m', 'uv']
env = job / 'env'
subprocess.run(uv + ['venv', '--python', '3.12', str(env)], check=True)
python = str(env / 'bin/python')
subprocess.run(uv + ['pip', 'install', '--python', python, '-r', str(root / 'requirements.txt')], check=True)
subprocess.run([python, '-m', 'ipykernel', 'install', '--sys-prefix', '--name', 'python3'], check=True)
books = sorted((root / 'notebooks').glob('*.ipynb'))
assert len(books) == 3
subprocess.run([str(env / 'bin/jupyter'), 'nbconvert', '--to', 'notebook', '--execute',
                '--inplace', '--ExecutePreprocessor.timeout=7200', *map(str, books)], cwd=root, check=True)
bundle = job / 'executed_notebooks.zip'
with ZipFile(bundle, 'w', ZIP_DEFLATED) as archive:
    for book in books:
        archive.write(book, book.name)
files.download(str(bundle))
```

**Verify the report.** Compare the tables in the [reference draft](reports/Final_Report_Reference.pdf) with `cluster_comparison.csv`, `outlier_comparison.csv`, `model_selection.csv` and `05_test_metrics.csv` under `outputs/tables/`. The `05_` prefix is retained from the original evaluation notebook. Fit times depend on the machine. The team prepares its own course submission report.
