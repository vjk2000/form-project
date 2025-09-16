#!/bin/bash

# Deploy script for form application
# This script automates the deployment process

set -e

echo "🚀 Starting deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    print_error "docker-compose is not installed. Please install it and try again."
    exit 1
fi

# Navigate to project root
cd "$(dirname "$0")/.."

print_status "Pulling latest changes from Git..."
git pull origin main

print_status "Building Docker images..."
docker-compose -f docker/docker-compose.yml build --no-cache

print_status "Stopping existing containers..."
docker-compose -f docker/docker-compose.yml down

print_status "Starting new containers..."
docker-compose -f docker/docker-compose.yml up -d

print_status "Waiting for services to start..."
sleep 30

# Health check
print_status "Performing health check..."
if curl -f http://localhost/health > /dev/null 2>&1; then
    print_status "✅ Health check passed!"
else
    print_error "❌ Health check failed!"
    print_status "Checking container logs..."
    docker-compose -f docker/docker-compose.yml logs --tail=50
    exit 1
fi

# Clean up old images
print_status "Cleaning up old Docker images..."
docker system prune -f

print_status "🎉 Deployment completed successfully!"
print_status "Application is running at: http://localhost"

# Show running containers
print_status "Running containers:"
docker-compose -f docker/docker-compose.yml ps