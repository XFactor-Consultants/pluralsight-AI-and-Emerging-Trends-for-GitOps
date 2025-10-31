# Pick a recent Knative release (example shown; update as desired)
export KNATIVE_VERSION="knative-v1.14.0"

# 1) Serving CRDs
kubectl apply -f "https://github.com/knative/serving/releases/download/${KNATIVE_VERSION}/serving-crds.yaml"

# 2) Serving core
kubectl apply -f "https://github.com/knative/serving/releases/download/${KNATIVE_VERSION}/serving-core.yaml"

# 3) Kourier (ingress)
kubectl apply -f "https://github.com/knative/net-kourier/releases/download/${KNATIVE_VERSION}/kourier.yaml"

# Set Kourier as the ingress class for Knative
kubectl patch configmap/config-network -n knative-serving \
  --type merge -p '{"data":{"ingress.class":"kourier.ingress.networking.knative.dev"}}'

# Configure a magic local domain (nip.io) so we don’t need DNS
kubectl patch configmap/config-domain -n knative-serving \
  --type merge -p '{"data":{"127.0.0.1.nip.io":""}}'

# Wait for pods to be ready
kubectl get pods -n knative-serving
kubectl get pods -n kourier-system

