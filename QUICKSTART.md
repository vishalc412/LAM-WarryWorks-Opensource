# WarryWorks LMS - Quick Start Guide

Get the WarryWorks NBFC Loan Management System up and running in 5 minutes!

## Prerequisites

Make sure you have installed:
- **Docker** 24.x+ ([Install Docker](https://docs.docker.com/get-docker/))
- **Docker Compose** ([Install Docker Compose](https://docs.docker.com/compose/install/))
- **Git** ([Install Git](https://git-scm.com/downloads))

Minimum System Requirements:
- 8GB RAM
- 20GB free disk space
- Internet connection for downloading images

## Step 1: Clone Repository

```bash
git clone https://github.com/warryworks/lms.git
cd lms
```

## Step 2: Configure Environment

```bash
# Copy environment template
cp backend/.env.example backend/.env

# Optional: Edit configuration (you can use defaults for development)
# nano backend/.env
```

## Step 3: Start Services

```bash
# Start all services (Backend, Frontend, PostgreSQL, Redis, Nginx)
docker-compose up -d

# Check status
docker-compose ps
```

Expected output:
```
NAME                    STATUS              PORTS
warryworks-backend      running             0.0.0.0:8000->8000/tcp
warryworks-frontend     running             0.0.0.0:3000->3000/tcp
warryworks-postgres     running (healthy)   0.0.0.0:5432->5432/tcp
warryworks-redis        running (healthy)   0.0.0.0:6379->6379/tcp
warryworks-api-gateway  running (healthy)   0.0.0.0:80->80/tcp
```

## Step 4: Initialize Database

```bash
# Run database migrations
docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_initial_schema.sql

# Load seed data
docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_seed_data.sql
```

## Step 5: Access Application

Open your browser and navigate to:

### 🌐 Frontend Application
**URL**: http://localhost:3000

**Default Login**:
- Email: `admin@warryworks.com`
- Password: `Admin@123`

### 📚 API Documentation
**URL**: http://localhost/api/docs

Interactive Swagger UI for testing APIs

### 🔌 API Gateway
**URL**: http://localhost/api/v1

Direct API access through Nginx gateway

### 🗄️ Database Management (Optional)
**URL**: http://localhost:5050

To enable pgAdmin:
```bash
docker-compose --profile dev up -d
```

**pgAdmin Login**:
- Email: `admin@warryworks.com`
- Password: `admin_password_change_in_prod`

## Step 6: Test the API

### Using curl

```bash
# Login and get access token
curl -X POST "http://localhost/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin@warryworks.com",
    "password": "Admin@123"
  }'

# Save the access_token from response, then use it:
export TOKEN="your_access_token_here"

# List customers
curl -X GET "http://localhost/api/v1/customers" \
  -H "Authorization: Bearer $TOKEN"

# Get loan products
curl -X GET "http://localhost/api/v1/loan-products" \
  -H "Authorization: Bearer $TOKEN"
```

### Using Swagger UI

1. Go to http://localhost/api/docs
2. Click on "Authorize" button
3. Login using the `/api/v1/auth/login` endpoint
4. Copy the `access_token` from response
5. Paste in authorization dialog (format: `Bearer <token>`)
6. Test any API endpoint interactively

## Common Commands

### View Logs

```bash
# All services
docker-compose logs -f

# Backend only
docker-compose logs -f backend

# Last 100 lines
docker-compose logs --tail=100 backend
```

### Stop Services

```bash
# Stop all services
docker-compose stop

# Stop specific service
docker-compose stop backend

# Stop and remove containers
docker-compose down

# Stop and remove with volumes (WARNING: deletes data)
docker-compose down -v
```

### Restart Services

```bash
# Restart all
docker-compose restart

# Restart specific service
docker-compose restart backend
```

### Execute Commands in Container

```bash
# Backend shell
docker-compose exec backend bash

# PostgreSQL shell
docker-compose exec postgres psql -U postgres -d warryworks_lms

# Redis CLI
docker-compose exec redis redis-cli
```

## Troubleshooting

### Port Already in Use

If you see "port is already allocated" error:

```bash
# Check what's using the port
sudo lsof -i :8000  # or :3000, :80, etc.

# Either stop the conflicting service or change ports in docker-compose.yml
```

### Database Connection Error

```bash
# Check if PostgreSQL is running
docker-compose ps postgres

# View PostgreSQL logs
docker-compose logs postgres

# Restart database
docker-compose restart postgres
```

### Backend Not Starting

```bash
# View backend logs
docker-compose logs backend

# Check if dependencies are installed
docker-compose exec backend pip list

# Rebuild backend image
docker-compose up -d --build backend
```

### Frontend Not Loading

```bash
# View frontend logs
docker-compose logs frontend

# Restart frontend
docker-compose restart frontend

# Rebuild frontend image
docker-compose up -d --build frontend
```

### Reset Everything

```bash
# Stop all services and remove volumes
docker-compose down -v

# Remove all images
docker-compose down --rmi all

# Start fresh
docker-compose up -d
```

## Next Steps

### 1. Explore the System

- Browse the API documentation at http://localhost/api/docs
- Review database schema in `/database/migrations/001_initial_schema.sql`
- Check sample data in `/database/seeds/001_seed_data.sql`

### 2. Create Sample Data

```bash
# Create a customer
curl -X POST "http://localhost/api/v1/customers" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "John",
    "last_name": "Doe",
    "phone": "9876543210",
    "email": "john.doe@example.com",
    "date_of_birth": "1990-01-01",
    "gender": "male",
    "pan": "ABCDE1234F"
  }'
```

### 3. Development

- Backend code is in `./backend/app/`
- API endpoints are in `./backend/app/api/v1/endpoints/`
- Frontend code goes in `./frontend/src/`
- Database migrations in `./database/migrations/`

### 4. Configuration

Update environment variables in `backend/.env`:
- Database credentials
- Third-party API keys (CIBIL, Aadhaar, Payment gateway)
- Email/SMS configuration
- AWS credentials for S3

### 5. Production Deployment

See [Deployment Guide](./docs/deployment/DEPLOYMENT_GUIDE.md) for production setup instructions.

## Support

Need help?

- **Documentation**: Check `/docs` directory
- **API Reference**: http://localhost/api/docs
- **Issues**: Report on GitHub
- **Email**: support@warryworks.com

## What's Included

✅ **Backend API** - 199+ RESTful endpoints
✅ **Database** - PostgreSQL with 120+ tables
✅ **Caching** - Redis for performance
✅ **API Gateway** - Nginx with rate limiting
✅ **Documentation** - Interactive Swagger UI
✅ **Sample Data** - Pre-loaded customers and loan products

## License

MIT License - See LICENSE file for details.

---

**Ready to build? Start coding! 🚀**
