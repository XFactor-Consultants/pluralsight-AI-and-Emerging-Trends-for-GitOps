import os, pickle, json
from fastapi import FastAPI
from pydantic import BaseModel
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression

# Model + metadata are baked into the image at build time
MODEL_PATH = os.getenv("MODEL_PATH", "/model/model.pkl")
META_PATH = os.getenv("META_PATH", "/model/meta.json")

# Load artifacts
with open(MODEL_PATH, "rb") as f:
    model = pickle.load(f)
with open(META_PATH, "r") as f:
    meta = json.load(f)

app = FastAPI()

class Features(BaseModel):
    sepal_length: float
    sepal_width: float
    petal_length: float
    petal_width: float

@app.get("/version")
def version():
    return meta

@app.post("/predict")
def predict(x: Features):
    sample = [[x.sepal_length, x.sepal_width, x.petal_length, x.petal_width]]
    pred = int(model.predict(sample)[0])
    return {"class": pred}

