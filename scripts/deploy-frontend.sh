
#!/bin/bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

AWS_REGION="us-east-1"

S3_BUCKET="${FRONTEND_S3_BUCKET:?Set FRONTEND_S3_BUCKET first}"
CLOUDFRONT_DISTRIBUTION_ID="${CLOUDFRONT_DISTRIBUTION_ID:?Set CLOUDFRONT_DISTRIBUTION_ID first}"

FRONTEND_BUILD_DIR="frontend/dist"

# --------------------------------------------------
# Validate build directory
# --------------------------------------------------

echo "Checking frontend build directory..."

if [ ! -d "${FRONTEND_BUILD_DIR}" ]; then
    echo "ERROR: Frontend build directory not found."
    echo "Run the frontend build before deploying."
    exit 1
fi

if [ ! -f "${FRONTEND_BUILD_DIR}/index.html" ]; then
    echo "ERROR: index.html not found in frontend build directory."
    exit 1
fi

# --------------------------------------------------
# Verify AWS authentication
# --------------------------------------------------

echo "Checking AWS credentials..."

aws sts get-caller-identity > /dev/null

echo "AWS authentication successful."

# --------------------------------------------------
# Deploy frontend to S3
# --------------------------------------------------

echo "Uploading frontend files to S3..."

aws s3 sync "${FRONTEND_BUILD_DIR}/" "s3://${S3_BUCKET}/" \
    --delete \
    --region "${AWS_REGION}"

echo "Frontend files uploaded successfully."

# --------------------------------------------------
# Invalidate CloudFront cache
# --------------------------------------------------

echo "Creating CloudFront invalidation..."

INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id "${CLOUDFRONT_DISTRIBUTION_ID}" \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)

echo "CloudFront invalidation created."
echo "Invalidation ID: ${INVALIDATION_ID}"

# --------------------------------------------------
# Deployment completed
# --------------------------------------------------

echo "----------------------------------------"
echo "Frontend deployment completed!"
echo "S3 Bucket: ${S3_BUCKET}"
echo "CloudFront Distribution: ${CLOUDFRONT_DISTRIBUTION_ID}"
echo "----------------------------------------"
