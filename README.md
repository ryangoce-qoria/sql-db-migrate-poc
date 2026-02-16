# SQL Server Database Migrations with db-migrate

This project provides a complete setup for running SQL Server database migrations using Docker and db-migrate, with GitHub Actions CI/CD.

## Prerequisites

- Docker Desktop installed and running
- Node.js and npm installed

## Setup

1. Install dependencies:
```bash
npm install
```

2. Make the migration scripts executable:
```bash
chmod +x test-migrate.sh prod-migrate.sh
```

## Usage

### Local Testing with Docker

Run migrations against a local SQL Server in Docker:
```bash
./test-migrate.sh
```

This will:
- Start a SQL Server 2022 Docker container
- Wait for SQL Server to be ready
- Create the database
- Run all pending migrations

### Production Migrations

Run migrations against a production database:
```bash
export DB_USER='your_username'
export DB_PASSWORD='your_password'
export DB_HOST='your_server.database.windows.net'
export DB_NAME='your_database'
export DB_PORT='1433'

./prod-migrate.sh
```

Or skip confirmation prompt:
```bash
SKIP_CONFIRMATION=true ./prod-migrate.sh
```

### Create a new migration

```bash
npm run migrate:create -- <migration-name>
```

For SQL-based migrations:
```bash
npm run migrate:create -- <migration-name> --sql-file
```

### Rollback migrations

```bash
npm run migrate:down
```

### Reset all migrations

```bash
npm run migrate:reset
```

## GitHub Actions Workflow

The project includes a CI/CD workflow that:

1. **Test Job** (runs on all pushes and PRs):
   - Starts SQL Server service container
   - Runs all migrations
   - Verifies data was inserted
   - Tests rollback functionality

2. **Deploy Job** (runs only on main/master branch):
   - Runs migrations against production database
   - Uses GitHub Secrets for credentials

### Required GitHub Secrets

Add these secrets to your GitHub repository:
- `PROD_DB_USER` - Production database username
- `PROD_DB_PASSWORD` - Production database password
- `PROD_DB_HOST` - Production database server
- `PROD_DB_NAME` - Production database name
- `PROD_DB_PORT` - Production database port (usually 1433)

## Configuration

### Local Testing (test-migrate.sh)
- Container name: `sqlserver-migrate`
- SA Password: `YourStrong@Passw0rd`
- Database: `TestDB`
- Port: `1433`

### Production (database.json)
Uses environment variables for security:
- `DB_USER`
- `DB_PASSWORD`
- `DB_HOST`
- `DB_NAME`
- `DB_PORT`

## Sample Migrations

The project includes two sample migrations:

1. **create-users-table**: Creates a Users table with sample data
2. **create-posts-table**: Creates a Posts table with a foreign key to Users

## Connecting to SQL Server

After running migrations, connect to the local test database:
```bash
docker exec -it sqlserver-migrate /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Passw0rd' -C -d TestDB
```

Remember to type `GO` after your SQL queries to execute them:
```sql
SELECT * FROM Users
GO

SELECT * FROM Posts
GO
```

## Stopping the Container

```bash
docker stop sqlserver-migrate
```

## Cleaning Up

```bash
docker stop sqlserver-migrate
docker rm sqlserver-migrate
```
