
#!/bin/bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

NAMESPACE="starttech"
DEPLOYMENT_NAME="starttech-backend"

# Optional revision number supplied as an argument
REVISION="${1:-}"

echo "========================================"
echo " StartTech Backend Rollback"
echo "========================================"

# --------------------------------------------------
# 1. Verify Kubernetes connectivity
# --------------------------------------------------

echo ""
echo "[1/4] Checking Kubernetes connectivity..."

kubectl cluster-info

# --------------------------------------------------
# 2. Check Deployment exists
# --------------------------------------------------

echo ""
echo "[2/4] Checking backend Deployment..."

kubectl get deployment "${DEPLOYMENT_NAME}" \
    --namespace "${NAMESPACE}"

# --------------------------------------------------
# 3. Display deployment history
# --------------------------------------------------

echo ""
echo "[3/4] Displaying deployment history..."

kubectl rollout history deployment/"${DEPLOYMENT_NAME}" \
    --namespace "${NAMESPACE}"

# --------------------------------------------------
# 4. Perform rollback
# --------------------------------------------------

echo ""
echo "[4/4] Starting rollback..."

if [ -n "${REVISION}" ]; then

    echo "Rolling back to revision ${REVISION}..."

    kubectl rollout undo deployment/"${DEPLOYMENT_NAME}" \
        --namespace "${NAMESPACE}" \
        --to-revision="${REVISION}"

else

    echo "Rolling back to the previous revision..."

    kubectl rollout undo deployment/"${DEPLOYMENT_NAME}" \
        --namespace "${NAMESPACE}"

fi

# --------------------------------------------------
# Verify rollback
# --------------------------------------------------

echo ""
echo "Waiting for rollback to complete..."

kubectl rollout status deployment/"${DEPLOYMENT_NAME}" \
    --namespace "${NAMESPACE}" \
    --timeout=180s

echo ""
echo "========================================"
echo " Backend rollback completed!"
echo "========================================"

# Display current Deployment image
kubectl get deployment "${DEPLOYMENT_NAME}" \
    --namespace "${NAMESPACE}" \
    -o jsonpath='{.spec.template.spec.containers[?(@.name=="backend")].image}'

echo ""
