# Diabetes readmission: final analysis

**Team:** Simon Doan · Ertugrul Yurtseven · Kazi Boni Amin

Predict **recorded readmission within 30 days at discharge** using the UCI Diabetes
130-US Hospitals dataset. The analysis covers EDA, clustering, outlier detection,
feature selection, classification, tuning and held-out evaluation.

## Install and run

Python **3.12** is recommended. Start in the project root:

```bash
python -m pip install -r requirements.txt
python -m notebook
```

Select the Python environment where the requirements were installed. Run every
cell in the following order, saving the executed notebook outputs:

| Notebook | Work | Required input / generated handoff |
|---|---|---|
| `notebooks/01_data_preparation_eda.ipynb` | Validate source data, define patient splits, EDA, exploratory MI and PCA | Raw CSV → `data/processed/cohort.csv` |
| `notebooks/02_clustering_outliers.ipynb` | Three clustering methods and three outlier detectors | Development partition of cohort |
| `notebooks/03_training_evaluation.ipynb` | Patient-grouped CV, fold-specific preprocessing/MI, three classifier families, random search, calibration and held-out evaluation | Cohort → CV/test tables and figures |

Run 01 first, then 02 and 03. Each notebook runs independently in a fresh kernel
once its required input exists. 03 shares its fitted objects between training and
evaluation, so no model handoff file or repeated base-classifier fitting is needed.
Restart 03's kernel and run all its cells when changing its code or the cohort.

**Google Colab / Kaggle:** upload or clone the project, change to its root with
`%cd /path/to/project`, and run `%pip install -r requirements.txt`. If installation
changes already-imported libraries, restart the runtime and return to the project
root before running the cells. Keep the same project files/output directory
available between notebooks, or rerun 01 after a runtime reset. No GPU is
needed. The notebooks use relative paths from either the root or `notebooks/`.

Allow several minutes for training and tuning; runtime depends on the computer.
01 also writes a dense development CSV, and PCA uses a dense matrix. Use a runtime
with several GB of available RAM. Timings printed in 03 are measured results,
not portable speed guarantees.

## Download the dataset

The code ZIP intentionally does **not** contain a dataset.

1. Open [UCI Diabetes 130-US Hospitals, 1999–2008](https://doi.org/10.24432/C5230J).
2. Select **Download** and extract the downloaded archive.
3. Copy `diabetic_data.csv` to `<project root>/data/diabetic_data.csv`; create the
   `data/` folder if needed. Avoid an extra nested dataset directory.
4. `IDS_mapping.csv` describes admission/discharge codes. You may put it in
   `data/` for reference; the notebooks do not require it for execution.
5. Run notebook 01 to regenerate the cohort and split columns. Do not manually
   divide the data or download a different processed version.

The source has 101,766 encounters, 71,518 patients and 50 columns. The cohort
excludes death/hospice discharge codes 11, 13, 14, 19, 20 and 21. Target `<30` is 1;
`NO` and `>30` are 0. `?` is missing; laboratory `None` means not performed.
Dataset attribution: John Clore, Krzysztof Cios, Jon DeShazo and Beata Strack,
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Experimental design and leakage controls

- Fixed seed 459; approximately 60/20/20 development/calibration/test splits.
  Expected encounters: **59,670 / 19,746 / 19,927**. Every patient's encounters
  stay in one partition.
- EDA, clustering and outlier analysis use development data. Target is used for
  descriptive profiles, never as an unsupervised input. All eligible rows are
  retained for classification; detector flags do not establish data errors.
- Classification excludes encounter/patient IDs, original outcome, target and
  split metadata. At discharge, length of stay, discharge disposition and
  encounter medication counts are candidate inputs; this is not an admission-time
  forecasting task.
- 03 uses five patient-grouped CV folds. Missingness filtering, MI selection,
  imputation, scaling and one-hot encoding are fitted inside each training fold.
  Do not train CV classifiers directly on 01's already-encoded `training.csv`.
- Compare all eligible raw inputs with the top 20 inputs by MI. Numeric columns
  are standardized; rare categorical levels are grouped when one-hot encoding.
- Logistic regression, random forest and XGBoost each compare the baseline with
  four randomized candidates using mean CV average precision. A baseline remains
  selected when no sampled candidate improves its CV AP. This is a limited random
  search, not an exhaustive search. All selected settings are exported.
- No synthetic augmentation or oversampling is performed. Class imbalance is
  assessed using AP, recall and dummy baselines; class-weight settings are among
  the logistic-regression/random-forest development-CV candidates.
- The final experiment is selected using development CV only. Sigmoid calibration
  uses calibration patients with frozen development-trained models. Threshold 0.5
  is fixed in advance; test results do not change model choice or threshold.
- PCA in 01 is exploratory: standardized numeric columns and unscaled one-hot
  columns contribute differently to variance. Its 65 components/95.11% retained
  variance do not imply classifier accuracy, and PCA is not the classifier input.

## Outputs and interpretation

03 exports model-selection, full search candidate and fold-score tables, feature
rankings and held-out results under `outputs/tables/03_*.csv`. It also exports
`03_feature_tuning_comparison.csv`, encounter probabilities, a split summary and
an evaluation design JSON. 02 exports clustering/outlier comparison and Jaccard
tables. Figures include confusion matrices, ROC/precision-recall curves, feature
selection comparisons and a reliability diagram. Metrics include accuracy,
precision, recall, F1, ROC-AUC, average precision, Brier score and log loss.
Baseline/selected stages and raw/sigmoid probabilities are explicitly labelled.
No fitted model artifacts are required between notebooks.

Use the latest executed outputs as the source for the team's own report. Accuracy
alone is misleading with this class imbalance. Report recall and the all-negative
baseline. Calibration can worsen held-out probability quality; do not assume an
improvement. Historical US data and incomplete recorded readmission capture limit
interpretation. These are internal evaluation results, not clinical validation.

## Final submission packaging

The code package contains **exactly three notebooks**, matching the updated
course announcement. The earlier five notebooks are consolidated into these three;
do not include the old copies in the submission ZIP.

Submit the report PDF separately. For three members the updated report-body limit
is six pages, excluding the title page and references. Include the submission
[GitHub repository](https://github.com/Marchosias405/CMPT-455-GenoMining-) in it.
The guidelines require each member's own commits and the specified teaching-team
repository access; confirm these with the team.

Include notebooks with outputs, README, requirements and any needed config in the
code ZIP. Exclude `data/`, `outputs/prepared/`, `outputs/models/`, encounter-level
prediction CSVs, virtual environments, caches and repository metadata. Generate
intermediate data and model files by running the notebooks.

The project guidelines permit AI-assisted code development but require report
text to be written by the students without LLM-generated or rewritten prose.
