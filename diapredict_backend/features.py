"""P7 feature representation for DiaPredict (final model: P7 + XGBoost).

The user enters 6 patient attributes. The 6 derived features below are
calculated automatically from those 6 attributes (they are NOT new patient
attributes). Total model features = 12.

This file is used both when the model was trained and inside the Flask
backend, so the features are always built in exactly the same way.
"""
import pandas as pd

# 6 patient attributes entered by the nurse/doctor
PATIENT_ATTRIBUTES = [
    "FastingBloodSugar",      # mg/dL
    "HbA1c",                  # %
    "FrequentUrination",      # 0/1
    "Hypertension",           # 0/1
    "ExcessiveThirst",        # 0/1
    "UnexplainedWeightLoss",  # 0/1
]

# 6 derived features (calculated automatically)
DERIVED_FEATURES = [
    "FBS_high",                     # FBS >= 126 mg/dL (ADA/WHO threshold)
    "HbA1c_high",                   # HbA1c >= 6.5 %   (ADA/WHO threshold)
    "Both_high",                    # FBS_high AND HbA1c_high
    "SymptomCount",                 # FrequentUrination + ExcessiveThirst + UnexplainedWeightLoss
    "PositiveCount",                # SymptomCount + Hypertension
    "MarkerCount_x_PositiveCount",  # (FBS_high + HbA1c_high) x PositiveCount
]

# exact column order used by the model (12 model features)
MODEL_FEATURES = PATIENT_ATTRIBUTES + DERIVED_FEATURES

FBS_THRESHOLD = 126.0
HBA1C_THRESHOLD = 6.5


def build_model_features(data):
    """Take the 6 patient attributes and return a DataFrame with the
    12 model features in the exact training order."""
    df = pd.DataFrame(data, columns=PATIENT_ATTRIBUTES).copy()
    df["FBS_high"] = (df["FastingBloodSugar"] >= FBS_THRESHOLD).astype(int)
    df["HbA1c_high"] = (df["HbA1c"] >= HBA1C_THRESHOLD).astype(int)
    df["Both_high"] = df["FBS_high"] * df["HbA1c_high"]
    df["SymptomCount"] = (df["FrequentUrination"] + df["ExcessiveThirst"]
                          + df["UnexplainedWeightLoss"])
    df["PositiveCount"] = df["SymptomCount"] + df["Hypertension"]
    df["MarkerCount_x_PositiveCount"] = (df["FBS_high"] + df["HbA1c_high"]) * df["PositiveCount"]
    return df[MODEL_FEATURES]
