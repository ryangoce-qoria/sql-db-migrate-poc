#!/bin/bash

# Configuration
CONTAINER_NAME="sqlserver-migrate"
SA_PASSWORD="YourStrong@Passw0rd"
DB_NAME="TestDB"
SQL_PORT="1433"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting SQL Server Migration Script${NC}"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Docker is not running. Please start Docker first.${NC}"
    exit 1
fi

# Stop and remove existing container if it exists
if [ "$(docker ps -aq -f name=${CONTAINER_NAME})" ]; then
    echo -e "${YELLOW}Removing existing container...${NC}"
    docker stop ${CONTAINER_NAME} > /dev/null 2>&1
    docker rm ${CONTAINER_NAME} > /dev/null 2>&1
fi

# Start SQL Server container
echo -e "${GREEN}Starting SQL Server container...${NC}"
docker run -d \
    --name ${CONTAINER_NAME} \
    -e "ACCEPT_EULA=Y" \
    -e "SA_PASSWORD=${SA_PASSWORD}" \
    -p ${SQL_PORT}:1433 \
    mcr.microsoft.com/mssql/server:2022-latest

# Wait for SQL Server to start
echo -e "${YELLOW}Waiting for SQL Server to be ready...${NC}"
sleep 20

# Check if SQL Server is ready
MAX_RETRIES=10
RETRY_COUNT=0
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if docker exec ${CONTAINER_NAME} /opt/mssql-tools18/bin/sqlcmd \
        -S localhost -U sa -P "${SA_PASSWORD}" -C \
        -Q "SELECT 1" > /dev/null 2>&1; then
        echo -e "${GREEN}SQL Server is ready!${NC}"
        break
    fi
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo -e "${YELLOW}Waiting... (${RETRY_COUNT}/${MAX_RETRIES})${NC}"
    sleep 3
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo -e "${RED}SQL Server failed to start properly${NC}"
    exit 1
fi

# Create database
echo -e "${GREEN}Creating database ${DB_NAME}...${NC}"
docker exec ${CONTAINER_NAME} /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "${SA_PASSWORD}" -C \
    -Q "IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = '${DB_NAME}') CREATE DATABASE ${DB_NAME}"

# Run db-migrate
echo -e "${GREEN}Running migrations...${NC}"
npx db-migrate up -e sql-server

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Migrations completed successfully!${NC}"
else
    echo -e "${RED}✗ Migrations failed${NC}"
    exit 1
fi

echo -e "${GREEN}Done! SQL Server is running on port ${SQL_PORT}${NC}"
echo -e "${YELLOW}Container name: ${CONTAINER_NAME}${NC}"
echo -e "${YELLOW}To connect: docker exec -it ${CONTAINER_NAME} /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P '${SA_PASSWORD}' -C -d ${DB_NAME}${NC}"
echo -e "${YELLOW}To stop: docker stop ${CONTAINER_NAME}${NC}"
