#!/bin/bash

# Production Migration Script
# This script runs migrations against a production database
# It requires environment variables to be set for database connection

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Production Database Migration${NC}"

# Check required environment variables
required_vars=("DB_USER" "DB_PASSWORD" "DB_HOST" "DB_NAME" "DB_PORT")
missing_vars=()

for var in "${required_vars[@]}"; do
    if [ -z "${!var}" ]; then
        missing_vars+=("$var")
    fi
done

if [ ${#missing_vars[@]} -gt 0 ]; then
    echo -e "${RED}Error: Missing required environment variables:${NC}"
    for var in "${missing_vars[@]}"; do
        echo -e "${RED}  - $var${NC}"
    done
    echo ""
    echo "Please set these environment variables before running this script."
    echo "Example:"
    echo "  export DB_USER='your_username'"
    echo "  export DB_PASSWORD='your_password'"
    echo "  export DB_HOST='your_server.database.windows.net'"
    echo "  export DB_NAME='your_database'"
    echo "  export DB_PORT='1433'"
    exit 1
fi

echo -e "${YELLOW}Database Configuration:${NC}"
echo -e "  Server: ${DB_HOST}"
echo -e "  Database: ${DB_NAME}"
echo -e "  Port: ${DB_PORT}"
echo -e "  User: ${DB_USER}"
echo ""

# Confirm production migration
if [ "$SKIP_CONFIRMATION" != "true" ]; then
    echo -e "${YELLOW}WARNING: You are about to run migrations on a production database.${NC}"
    read -p "Are you sure you want to continue? (yes/no): " -r
    echo
    if [[ ! $REPLY =~ ^[Yy]es$ ]]; then
        echo -e "${RED}Migration cancelled.${NC}"
        exit 1
    fi
fi

# Run db-migrate
echo -e "${GREEN}Running production migrations...${NC}"
npx db-migrate up -e production

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Production migrations completed successfully!${NC}"
else
    echo -e "${RED}✗ Production migrations failed${NC}"
    exit 1
fi
