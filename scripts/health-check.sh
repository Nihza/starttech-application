
#!/bin/bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

NAMESPACE="starttech"
DEPLOYMENT_NAME="starttech-backend"
SERVICE_NAME="starttech-backend-service"
POD_SELECTOR="app=starttech-backend"

echo "========================================"
echo " StartTech Backend Health Check"
echo "========================================"

# --------------------------------------------------
# 1. Check Kubernetes connectivity
# --------------------------------------------------

echo ""
echo "[1/5] Checking Kubernetes connectivity..."

kubectl cluster-info

# --------------------------------------------------
# 2. Check Deployment status
# --------------------------------------------------

echo ""
echo "[2/5] Checking backend Deployment..."

kubectl rollout status deployment/"${DEPLOYMENT_NAME}" \
    --namespace "${NAMESPACE}" \
    --timeout=30s

# --------------------------------------------------
# 3. Check backend Pods
# --------------------------------------------------

echo ""
echo "[3/5] Checking backend Pods..."

kubectl get pods \
    --namespace "${NAMESPACE}" \
    --selector "${POD_SELECTOR}" \
    --output wide

READY_PODS=$(kubectl get pods \
    --namespace "${NAMESPACE}" \
    --selector "${POD_SELECTOR}" \
    --field-selector=status.phase=Running \
    --no-headers | wc -l | tr -d ' ')

if [ "${READY_PODS}" -eq 0 ]; then
    echo "ERROR: No running backend Pods found."
    exit 1
fi

# --------------------------------------------------
# 4. Check Kubernetes Service
# --------------------------------------------------

echo ""
echo "[4/5] Checking backend Service..."

kubectl get service "${SERVICE_NAME}" \
    --namespace "${NAMESPACE}"

kubectl get endpoints "${SERVICE_NAME}" \
    --namespace "${NAMESPACE}"

# --------------------------------------------------
# 5. Check backend application health
# --------------------------------------------------

echo ""
echo "[5/5] Checking backend application health..."

kubectl run starttech-health-check \
    --namespace "${NAMESPACE}" \
    --image=curlimages/curl:8.12.1 \
    --restart=Never \
    --rm \
    --attach \
    --quiet \
    --command -- \
    curl --fail --silent --show-error \
    --max-time 10 \
    "http://${SERVICE_NAME}/health"

# --------------------------------------------------
# Final result
# --------------------------------------------------

echo ""
echo "========================================"
echo " Backend health checks passed!"
echo "========================================"
