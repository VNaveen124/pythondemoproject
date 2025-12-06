#!/bin/bash

AWS_REGION="ap-south-1"
ECR_URI="256364432032.dkr.ecr.ap-south-1.amazonaws.com/myapp"
VERSION=$(date +%Y%m%d-%H%M)
GIT_SHA=$(git rev-parse --short HEAD)

echo "🚀 Building Docker image with version: $VERSION and SHA: $GIT_SHA"

# Login to ECR
aws ecr get-login-password --region $AWS_REGION \
| docker login --username AWS --password-stdin $ECR_URI

# Build image
docker build -t myapp:$VERSION -t myapp:$GIT_SHA -t myapp:latest .

# Tag image for ECR
docker tag myapp:$VERSION $ECR_URI:$VERSION
docker tag myapp:$GIT_SHA $ECR_URI:$GIT_SHA
docker tag myapp:latest $ECR_URI:latest

# Push all tags
docker push $ECR_URI:$VERSION
docker push $ECR_URI:$GIT_SHA
docker push $ECR_URI:latest

echo "✅ Push complete: $ECR_URI:$VERSION"
echo "🧪 Tags published: $VERSION, $GIT_SHA, latest"

docker rmi $ECR_URI:$VERSION
docker rmi $ECR_URI:$GIT_SHA 
docker rmi $ECR_URI:latest

docker rmi myapp:$VERSION
docker rmi myapp:$GIT_SHA
docker rmi myapp:latest

echo "✅ Removed Images after pushing to ECR"
