# ===== Stage 1: train tiny model on iris (no external data) =====
FROM python:3.11-slim AS trainer
WORKDIR /work
RUN pip install --no-cache-dir scikit-learn==1.5.2
# Simple training script inline
RUN python - <<'PY'
import pickle, json, os
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
X, y = load_iris(return_X_y=True)
clf = LogisticRegression(max_iter=200).fit(X, y)
os.makedirs("/out", exist_ok=True)
with open("/out/model.pkl","wb") as f: pickle.dump(clf, f)
with open("/out/meta.json","w") as f: f.write(json.dumps({"model":"LogReg(Iris)","version":os.getenv("BUILD_TAG","dev")}))  # version injected at build
PY

# ===== Stage 2: minimal runtime image =====
FROM python:3.11-slim
ENV MODEL_PATH=/model/model.pkl META_PATH=/model/meta.json PORT=8080
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
COPY --from=trainer /out /model
EXPOSE 8080
CMD ["uvicorn","app:app","--host","0.0.0.0","--port","8080"]

