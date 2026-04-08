#!/bin/bash

# =============================================================================
# AWS ECS Deployment Script for Startup Workspace
# =============================================================================
# This script builds the Docker image, pushes to ECR, and deploys to ECS
#
# Prerequisites:
#   - AWS CLI installed and configured
#   - Docker installed and running
#   - ECR repository created
#   - ECS cluster and service created
#
# Usage:
#   ./deploy-ecs.sh [environment]
#   ./deploy-ecs.sh production    # Deploy to production
#   ./deploy-ecs.sh staging       # Deploy to staging
# =============================================================================

set -e

# Configuration
ENVIRONMENT=${1:-production}
AWS_REGION=${AWS_REGION:-us-east-1}
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPOSITORY="startup-workspace"
ECS_CLUSTER="startup-workspace-cluster"
ECS_SERVICE="startup-workspace-service"
IMAGE_TAG=${2:-latest}

echo "🚀 Starting deployment to ${ENVIRONMENT}..."
echo "AWS Region: ${AWS_REGION}"
echo "Account ID: ${AWS_ACCOUNT_ID}"
echo "Image Tag: ${IMAGE_TAG}"

# =============================================================================
# Step 1: Build the application
# =============================================================================
echo ""
echo "📦 Step 1: Building Next.js application..."
npm ci
npm run build

# =============================================================================
# Step 2: Login to ECR
# =============================================================================
echo ""
echo "🔐 Step 2: Logging in to Amazon ECR..."
aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com

# =============================================================================
# Step 3: Build Docker image
# =============================================================================
echo ""
echo "🐳 Step 3: Building Docker image..."
docker build -t ${ECR_REPOSITORY}:${IMAGE_TAG} .

# =============================================================================
# Step 4: Tag and push to ECR
# =============================================================================
echo ""
echo "📤 Step 4: Pushing image to ECR..."
docker tag ${ECR_REPOSITORY}:${IMAGE_TAG} ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}
docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}

# Also tag as latest for production
docker tag ${ECR_REPOSITORY}:${IMAGE_TAG} ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:latest
docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:latest

echo "✅ Image pushed: ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}"

# =============================================================================
# Step 5: Update ECS service
# =============================================================================
echo ""
echo "🔄 Step 5: Updating ECS service..."
aws ecs update-service \
    --cluster ${ECS_CLUSTER} \
    --service ${ECS_SERVICE} \
    --force-new-deployment \
    --region ${AWS_REGION}

# =============================================================================
# Step 6: Wait for deployment
# =============================================================================
echo ""
echo "⏳ Step 6: Waiting for deployment to complete..."
echo "This may take a few minutes..."

aws ecs wait services-stable \
    --cluster ${ECS_CLUSTER} \
    --services ${ECS_SERVICE} \
    --region ${AWS_REGION}

# =============================================================================
# Deployment complete
# =============================================================================
echo ""
echo "✅ Deployment completed successfully!"
echo ""
echo "📋 Summary:"
echo "  - Environment: ${ENVIRONMENT}"
echo "  - Image: ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}"
echo "  - Cluster: ${ECS_CLUSTER}"
echo "  - Service: ${ECS_SERVICE}"
echo ""
echo "🔍 Check the AWS Console for service status:"
echo "  https://${AWS_REGION}.console.aws.amazon.com/ecs/home?region=${AWS_REGION}#/clusters/${ECS_CLUSTER}/services/${ECS_SERVICE}/details"
