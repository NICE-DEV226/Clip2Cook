#!/bin/bash

# Clip2Cook Production Deployment Script
# Usage: ./deploy.sh

set -e

echo "🚀 Starting Clip2Cook deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if .env file exists
if [ ! -f .env ]; then
    echo -e "${RED}❌ .env file not found!${NC}"
    echo "Create .env file with production variables:"
    echo "GEMINI_API_KEY=your_new_key"
    echo "GROQ_API_KEY=your_new_key"
    echo "SECURE_API_KEY=your_new_key"
    echo "ADMIN_API_KEY=your_new_key"
    echo "ANON_KEY=your_supabase_key"
    exit 1
fi

# Load environment variables
source .env

# Validate critical environment variables
REQUIRED_VARS=("GEMINI_API_KEY" "GROQ_API_KEY" "SECURE_API_KEY" "SUPABASE_URL" "ANON_KEY" "DATABASE_URL")
for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        echo -e "${RED}❌ Missing critical environment variable: $var${NC}"
        exit 1
    fi
done

echo -e "${GREEN}✅ Environment variables validated${NC}"

# Stop existing containers
echo -e "${YELLOW}🛑 Stopping existing containers...${NC}"
docker-compose -f docker-compose.prod.yml down

# Remove old images
echo -e "${YELLOW}🗑️ Cleaning up old images...${NC}"
docker image prune -f

# Build and start new containers
echo -e "${YELLOW}🔨 Building and starting containers...${NC}"
docker-compose -f docker-compose.prod.yml up -d --build

# Wait for services to be ready
echo -e "${YELLOW}⏳ Waiting for services to start...${NC}"
sleep 30

# Health check
echo -e "${YELLOW}🏥 Performing health check...${NC}"
if curl -f http://localhost:3000/health > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Backend is healthy!${NC}"
else
    echo -e "${RED}❌ Backend health check failed!${NC}"
    docker-compose -f docker-compose.prod.yml logs clip2cook-backend
    exit 1
fi

# Show running containers
echo -e "${GREEN}📊 Deployment status:${NC}"
docker-compose -f docker-compose.prod.yml ps

echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
echo -e "${YELLOW}📝 Next steps:${NC}"
echo "1. Update Flutter app with production URL"
echo "2. Test API endpoints"
echo "3. Monitor logs: docker-compose -f docker-compose.prod.yml logs -f"
echo "4. Set up SSL certificate"
echo "5. Configure domain DNS"