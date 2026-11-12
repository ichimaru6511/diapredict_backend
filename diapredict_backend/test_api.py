"""Quick test of the DiaPredict API (local or Render).
Usage:  python test_api.py                -> http://127.0.0.1:5000
        python test_api.py https://diapredict-backend-gmnl.onrender.com
"""
import sys
import requests

BASE = sys.argv[1].rstrip("/") if len(sys.argv) > 1 else "http://127.0.0.1:5000"

print("GET /health")
r = requests.get(BASE + "/health", timeout=90)
print(r.status_code, r.json(), "\n")

cases = {
    "high risk example": {"FastingBloodSugar": 150, "HbA1c": 7.5, "FrequentUrination": 1,
                          "Hypertension": 0, "ExcessiveThirst": 1, "UnexplainedWeightLoss": 0},
    "low risk example": {"FastingBloodSugar": 90, "HbA1c": 5.2, "FrequentUrination": 0,
                         "Hypertension": 0, "ExcessiveThirst": 0, "UnexplainedWeightLoss": 0},
    "outside training range (warning)": {"FastingBloodSugar": 250, "HbA1c": 11, "FrequentUrination": 1,
                                         "Hypertension": 1, "ExcessiveThirst": 1, "UnexplainedWeightLoss": 1},
    "missing field (error)": {"FastingBloodSugar": 150, "HbA1c": 7.5},
    "bad binary value (error)": {"FastingBloodSugar": 150, "HbA1c": 7.5, "FrequentUrination": 2,
                                 "Hypertension": 0, "ExcessiveThirst": 1, "UnexplainedWeightLoss": 0},
}
for name, body in cases.items():
    r = requests.post(BASE + "/predict", json=body, timeout=90)
    print(f"POST /predict  [{name}]  ->  {r.status_code}")
    print(r.json(), "\n")
