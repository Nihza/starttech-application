
#!/bin/bash

set -euo pipefail

# Configuration
AWS_REGION="us-east-1"
EKS_CLUSTER_NAME="${EKS_CLUSTER_NAME:?Set EKS_CLUSTER_NAME first}"
ECR_REPOSITORY="starttech-backend-api"
NAMESPACE="starttech"
DEPLOYMENT_NAME="starttech-backend"
CONTAINER_NAME="backend"

# Require an image tag
IMAGE_TAG="${1:?Usage: ./scripts/deploy-backend.sh <image-tag>}"

echo "Starting backend deployment..."

# Get AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
  --query Account \
  --output text)

ECR_IMAGE="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}"

echo "Image to deploy: ${ECR_IMAGE}"

# Connect kubectl to EKS
aws eks update-kubeconfig \
  --region "${AWS_REGION}" \
  --name "${EKS_CLUSTER_NAME}"

# Ensure namespace exists
kubectl apply -f k8s/namespace.yaml

# Inject the selected image into the Deployment manifest
sed "s|BACKEND_IMAGE_PLACEHOLDER|${ECR_IMAGE}|g" \
  k8s/deployment.yaml > /tmp/starttech-deployment.yaml

# Apply ConfigMap, Service and Ingress
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml

# Apply Deployment with the selected image
kubectl apply -f /tmp/starttech-deployment.yaml

# Wait for rollout
kubectl rollout status deployment/"${DEPLOYMENT_NAME}" \
  --namespace "${NAMESPACE}" \
  --timeout=180s

echo "Backend deployment completed successfully!"
