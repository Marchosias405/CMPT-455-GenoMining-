# Diabetes readmission: final analysis

**Team:** Simon Doan · Ertugrul Yurtseven · Kazi Boni Amin

Predict **recorded readmission within 30 days at discharge** using the UCI Diabetes
130-US Hospitals dataset. The analysis covers EDA, clustering, outlier detection,
feature selection, classification, tuning and held-out evaluation.

## Run in Google Colab

Open the notebooks in order and select **Runtime → Run all** in each one.

| Notebook | Work | Input and output |
|---|---|---|
| [01 · Data preparation and EDA](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/01_data_preparation_eda.ipynb) | Validate source data, define patient splits, EDA, exploratory MI and PCA | Kaggle CSV → `data/processed/cohort.csv` |
| [02 · Clustering and outlier detection](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/02_clustering_outliers.ipynb) | Three clustering methods and three outlier detectors | Cohort → comparison tables |
| [03 · Training and evaluation](https://colab.research.google.com/github/Marchosias405/CMPT-455-GenoMining-/blob/colab-runnable/notebooks/03_training_evaluation.ipynb) | Patient-grouped CV, fold-specific preprocessing and MI, model tuning, calibration and held-out evaluation | Cohort → CV and test tables and figures |

The setup cells install the pinned analysis packages in Colab. Notebook 01 downloads
and verifies `diabetic_data.csv` from the public Kaggle mirror, then saves
`data/processed/cohort.csv`. Notebooks 02 and 03 read that generated file.
If Colab opens a separate runtime, download `cohort.csv` from notebook 01's Files
panel and upload it to `data/processed/` in the new runtime before choosing **Run all**.
Results appear under `outputs/` in each notebook's Files panel.

For local Jupyter, install `requirements.txt` in the notebook's Python environment
and run the notebooks from the project root or its `notebooks/` folder. Allow several
minutes for training and tuning. PCA and the dense development CSV can use several
GB of RAM. CPU runtimes are sufficient.

## Dataset

Notebook 01 downloads the [Kaggle mirror](https://www.kaggle.com/datasets/brandao/diabetes)
of [UCI Diabetes 130-US Hospitals, 1999–2008](https://doi.org/10.24432/C5230J).
The Kaggle CSV is normalized to LF line endings and checked against the project
reference before use.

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
