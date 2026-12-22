from flask import Flask, request, jsonify
from flask_cors import CORS
import json
import os

from xgboost import XGBClassifier

from features import PATIENT_ATTRIBUTES, MODEL_FEATURES, build_model_features

app = Flask(__name__)
CORS(app)  # allow the Flutter app to call this API

# ---------- load the final model: P7 + XGBoost ----------
# The app sends 6 patient attributes. The backend builds 6 derived features
# from them (features.py), so the model receives 12 features in total.
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_DIR = os.path.join(BASE_DIR, "model")

with open(os.path.join(MODEL_DIR, "model_config.json")) as f:
    CONFIG = json.load(f)

model = XGBClassifier()
model.load_model(os.path.join(MODEL_DIR, CONFIG["model_file"]))

# safety check: the saved model must expect exactly the 12 features, in order
assert list(model.get_booster().feature_names) == MODEL_FEATURES, "feature order mismatch"
assert CONFIG["model_features"] == MODEL_FEATURES, "model_config.json does not match features.py"

MODEL_VERSION = CONFIG["model_version"]
THRESHOLD = CONFIG["threshold"]  # 0.5

# numerical attributes and the range seen in the training data
NUMERIC_RANGES = {
    "FastingBloodSugar": (70, 200),   # mg/dL
    "HbA1c": (4.0, 10.0)              # %
}

# yes/no attributes (must be 0 or 1)
BINARY_FEATURES = [
    "FrequentUrination",
    "Hypertension",
    "ExcessiveThirst",
    "UnexplainedWeightLoss"
]

DISCLAIMER = ("This result is a decision-support aid from a prototype machine "
              "learning model and has not been clinically validated. It is not a "
              "medical diagnosis and should be interpreted together with clinical "
              "judgement and confirmatory testing.")


@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "ok",
        "model_loaded": model is not None,
        "model_version": MODEL_VERSION,
        "patient_attributes": PATIENT_ATTRIBUTES,   # what the app sends (6)
        "n_model_features": len(MODEL_FEATURES)     # what the model uses (12)
    })


@app.route("/predict", methods=["POST"])
def predict():
    data = request.get_json(silent=True)
    if data is None:
        return jsonify({"error": "Request body must be JSON."}), 400

    # 1. check that all six patient attributes are present
    missing = []
    for f in PATIENT_ATTRIBUTES:
        if f not in data:
            missing.append(f)
    if len(missing) > 0:
        return jsonify({"error": "Missing fields", "missing": missing}), 400

    values = {}
    warnings = []

    # 2. check the numerical attributes
    for f in NUMERIC_RANGES:
        try:
            value = float(data[f])
        except (TypeError, ValueError):
            return jsonify({"error": f + " must be a number."}), 400
        if value <= 0:
            return jsonify({"error": f + " must be greater than 0."}), 400

        low, high = NUMERIC_RANGES[f]
        if value < low or value > high:
            warnings.append(f + " (" + str(value) + ") is outside the range used to "
                            "train the model (" + str(low) + "-" + str(high) + "). "
                            "The prediction may be less reliable.")
        values[f] = value

    # 3. check the yes/no attributes
    for f in BINARY_FEATURES:
        value = data[f]
        if value not in [0, 1] or isinstance(value, bool):
            return jsonify({"error": f + " must be 0 (No) or 1 (Yes)."}), 400
        values[f] = int(value)

    # 4. build the 12 model features (6 entered + 6 derived) and predict
    row = build_model_features([values])
    prob = float(model.predict_proba(row)[0, 1])

    if prob >= THRESHOLD:
        label = "Diabetes"
    else:
        label = "No Diabetes"

    return jsonify({
        "probability": round(prob * 100, 1),   # e.g. 87.5 (%)
        "prediction": label,
        "threshold": THRESHOLD,
        "model_version": MODEL_VERSION,
        "warnings": warnings,
        "disclaimer": DISCLAIMER
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
