#!/bin/bash

# =============================================================================
# DEVELOPMENT/DEMO ONLY STARTUP SCRIPT
# =============================================================================
# WARNING: This script is for development and demonstration purposes ONLY!
# 
# DO NOT USE IN PRODUCTION!
# 
# Production environments should use proper environment variable injection:
# - Docker: ENV directives in Dockerfile
# - Kubernetes: ConfigMaps and Secrets
# - systemd: Environment= directives in service files
# - Cloud platforms: Native environment variable management
# 
# This script violates production security best practices by:
# 1. Loading secrets from files instead of secure secret management
# 2. Not following 12-Factor App principles
# 3. Creating potential security vulnerabilities
# =============================================================================

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${RED}"
echo "=============================================="
echo "⚠️  DEVELOPMENT/DEMO SCRIPT WARNING ⚠️"
echo "=============================================="
echo "This script is for development/demo ONLY!"
echo "DO NOT use in production environments!"
echo "=============================================="
echo -e "${NC}"

# Check if we're in the right directory
if [ ! -f ".env" ]; then
    echo -e "${RED}Error: .env file not found in current directory!${NC}"
    echo "Please run this script from the project root directory."
    exit 1
fi

# Check if release exists
RELEASE_PATH="_build/prod/rel/album_example/bin/album_example"
if [ ! -f "$RELEASE_PATH" ]; then
    echo -e "${RED}Error: Release not found at $RELEASE_PATH${NC}"
    echo "Please build the release first:"
    echo "  make release"
    exit 1
fi

echo -e "${YELLOW}Loading environment variables from .env file...${NC}"

# Load environment variables from .env file
# Filter out comments and empty lines
export $(grep -v '^#' .env | grep -v '^$' | xargs)

# Validate required environment variables
if [ -z "$DATABASE_URL" ]; then
    echo -e "${RED}Error: DATABASE_URL is required but not set in .env file${NC}"
    exit 1
fi

echo -e "${GREEN}Environment variables loaded successfully${NC}"
echo -e "${GREEN}Starting Album Example application...${NC}"
echo ""

# Start the application
exec $RELEASE_PATH start