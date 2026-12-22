"""Verify that the SAVED final model reproduces the evaluated final predictions."""
import sys, json
import numpy as np, pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score, confusion_matrix
from xgboost import XGBClassifier
from features import PATIENT_ATTRIBUTES, MODEL_FEATURES, build_model_features

DATA, EVALUATED = sys.argv[1], sys.argv[2]   # dataset CSV, test_predictions_P7_XGB.csv
df = pd.read_csv(DATA)
y = df["Diagnosis"]; X = df.drop(columns=["PatientID", "DoctorInCharge", "Diagnosis"])
_, Xte, _, yte = train_test_split(X, y, test_size=0.2, stratify=y, random_state=42)

m = XGBClassifier(); m.load_model("model/diabetes_xgb_p7.json")
cfg = json.load(open("model/model_config.json"))
assert cfg["model_features"] == MODEL_FEATURES and len(MODEL_FEATURES) == 12
assert list(m.get_booster().feature_names) == MODEL_FEATURES, "feature order mismatch"

p = m.predict_proba(build_model_features(Xte[PATIENT_ATTRIBUTES]))[:, 1]
ev = pd.read_csv(EVALUATED)
assert (ev.row_index_in_dataset.values == Xte.index.values).all()
diff = np.abs(p - ev.prob_P7_XGB.values)
pred = (p >= 0.5).astype(int)
tn, fp, fn, tp = confusion_matrix(yte, pred).ravel()
print(f"records compared: {len(p)}")
print(f"max |prob difference| vs evaluated model: {diff.max():.2e}")
print(f"identical class predictions: {(pred == ev['pred_0.5'].values).all()}")
print(f"AUC {roc_auc_score(yte, p):.4f} | TP {tp} TN {tn} FP {fp} FN {fn}")
assert diff.max() < 1e-6 and (pred == ev["pred_0.5"].values).all()
print("VERIFIED: saved model == evaluated final model")
