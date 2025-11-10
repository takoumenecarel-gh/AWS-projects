#!/bin/bash

# AWS ECR Setup Script for utc-App
# This script creates the ECR repository and outputs the necessary configuration

set -e

# Configuration
AWS_REGION=${AWS_REGION:-us-east-1}
REPOSITORY_NAME=${REPOSITORY_NAME:-resume-app}

echo "🚀 Setting up AWS ECR for Resume App"
echo "Region: $AWS_REGION"
echo "Repository: $REPOSITORY_NAME"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed. Please install it first."
    echo "   https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html"
    exit 1
fi

# Check if AWS is configured
if ! aws sts get-caller-identity &> /dev/null; then
    echo "❌ AWS CLI is not configured. Please run 'aws configure' first."
    exit 1
fi

echo "✅ AWS CLI is configured"

# Get current AWS account info
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Account ID: $ACCOUNT_ID"

# Check if repository already exists
if aws ecr describe-repositories --repository-names $REPOSITORY_NAME --region $AWS_REGION &> /dev/null; then
    echo "⚠️  ECR repository '$REPOSITORY_NAME' already exists"
else
    echo "📦 Creating ECR repository..."
    aws ecr create-repository \
        --repository-name $REPOSITORY_NAME \
        --region $AWS_REGION \
        --image-scanning-configuration scanOnPush=true \
        --encryption-configuration encryptionType=AES256
    echo "✅ ECR repository created successfully"
fi

# Get repository details
REPOSITORY_URI=$(aws ecr describe-repositories \
    --repository-names $REPOSITORY_NAME \
    --region $AWS_REGION \
    --query 'repositories[0].repositoryUri' \
    --output text)

echo ""
echo "🎯 Repository Details:"
echo "   Repository Name: $REPOSITORY_NAME"
echo "   Repository URI: $REPOSITORY_URI"
echo "   Region: $AWS_REGION"

# Test ECR authentication
echo ""
echo "🔐 Testing ECR authentication..."
if aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $REPOSITORY_URI; then
    echo "✅ ECR authentication successful"
else
    echo "❌ ECR authentication failed"
fi

echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Add these secrets to your GitHub repository:"
echo "   - AWS_ACCESS_KEY_ID: (your AWS access key)"
echo "   - AWS_SECRET_ACCESS_KEY: (your AWS secret key)"
echo ""
echo "2. Update .github/workflows/deploy.yml if needed:"
echo "   - AWS_REGION: $AWS_REGION"
echo "   - ECR_REPOSITORY: $REPOSITORY_NAME"
echo ""
echo "3. Push your code to trigger the CI/CD pipeline:"
echo "   git add ."
echo "   git commit -m \"Initial commit\""
echo "   git push origin main"
echo ""
echo "🏆 Setup complete! Your ECR repository is ready for the CI/CD pipeline."