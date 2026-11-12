"""Train and save the FINAL locked model (P7 + XGBoost). No tuning here:
hyperparameters were locked after nested CV and full-training tuning."""
import json, sys
import numpy as np, pandas as pd
from sklearn.model_selection import train_test_split
from xgboost import XGBClassifier
import xgboost, sklearn
from features import PATIENT_ATTRIBUTES, MODEL_FEATURES, build_model_features

DATA = sys.argv[1] if len(sys.argv) > 1 else "diabetes_data.csv"
LOCKED = dict(learning_rate=0.05, max_depth=2, n_estimators=100, subsample=1.0)
MODEL_VERSION = "XGB-P7-12features-v2"

df = pd.read_csv(DATA)
y = df["Diagnosis"]
X = df.drop(columns=["PatientID", "DoctorInCharge", "Diagnosis"])
Xtr, Xte, ytr, yte = train_test_split(X, y, test_size=0.2, stratify=y, random_state=42)

model = XGBClassifier(eval_metric="logloss", random_state=42, n_jobs=1, **LOCKED)
model.fit(build_model_features(Xtr[PATIENT_ATTRIBUTES]), ytr)
model.save_model("model/diabetes_xgb_p7.json")          # portable XGBoost format (no pickle)

config = {
    "model_version": MODEL_VERSION,
    "model_file": "diabetes_xgb_p7.json",
    "algorithm": "XGBoost (binary:logistic)",
    "hyperparameters": LOCKED,
    "threshold": 0.5,
    "patient_attributes": PATIENT_ATTRIBUTES,
    "model_features": MODEL_FEATURES,
    "n_patient_attributes": 6, "n_derived_features": 6, "n_model_features": len(MODEL_FEATURES),
    "derived_feature_thresholds": {"FastingBloodSugar": 126.0, "HbA1c": 6.5},
    "training_data": "train_test_split(test_size=0.2, stratify=Diagnosis, random_state=42) -> 1,503 training records",
    "held_out_test_results": {"ROC_AUC": 0.955, "Accuracy": 0.952, "Precision": 0.940, "Recall": 0.940,
                              "Specificity": 0.960, "F1": 0.940, "TP": 141, "TN": 217, "FP": 9, "FN": 9,
                              "Brier": 0.044},
    "trained_with": {"xgboost": xgboost.__version__, "scikit-learn": sklearn.__version__,
                     "pandas": pd.__version__, "numpy": np.__version__},
}
json.dump(config, open("model/model_config.json", "w"), indent=2)
print("saved model/diabetes_xgb_p7.json and model/model_config.json")
