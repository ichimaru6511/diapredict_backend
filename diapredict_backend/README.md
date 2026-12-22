# Diabetes Prediction Backend (DiaPredict)

Flask API for the FYP "Mobile Application for Predicting Diabetes Using Machine
Learning Classification Techniques". Serves the selected **XGBoost (P7)** model,
model version `XGB-P7-12features-v2`.

The app sends 6 patient attributes. The backend builds 6 derived features from
them (`features.py`), so the model receives 12 features. Threshold = 0.50.

The dataset is synthetic (Kaggle, CC BY 4.0). Results are decision support only,
not a clinical diagnosis, and the model has not been clinically validated.

## Files
- `app.py`                       Flask API (`/health`, `/predict`)
- `features.py`                  Builds the 12 model features from the 6 attributes
- `model/diabetes_xgb_p7.json`   Saved XGBoost model
- `model/model_config.json`      Model version, threshold, feature order, test results
- `requirements.txt`             Python packages
- `train_final_model.py`         Re-creates the saved model from the training data
- `verify_model.py`              Checks the saved model and feature order
- `test_api.py`                  Test script (local or Render)

## Run locally
    pip install -r requirements.txt
    python app.py
    python test_api.py

## API
GET /health -> {"status": "ok", "model_loaded": true, "model_version": "XGB-P7-12features-v2", ...}

POST /predict (JSON body):
    {
      "FastingBloodSugar": 150,      (mg/dL, number)
      "HbA1c": 7.5,                  (%, number)
      "FrequentUrination": 1,        (0 = No, 1 = Yes)
      "Hypertension": 0,
      "ExcessiveThirst": 1,
      "UnexplainedWeightLoss": 0
    }

Response: probability (%), prediction ("Diabetes" / "No Diabetes"), threshold,
model_version, warnings, disclaimer.
