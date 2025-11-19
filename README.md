# WarryWorks NBFC Loan Management System

> Enterprise-grade loan lifecycle management platform for Non-Banking Financial Companies (NBFCs)

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Python](https://img.shields.io/badge/python-3.11+-blue.svg)
![Node](https://img.shields.io/badge/node-20+-green.svg)
![Docker](https://img.shields.io/badge/docker-24+-blue.svg)

## 🚀 Overview

WarryWorks LMS is a comprehensive loan management system designed to handle the complete loan lifecycle from origination through collection, with full RBI compliance for Indian NBFCs.

### Key Features

- ✅ **Loan Origination** - Digital application, KYC verification, credit assessment
- ✅ **Loan Management** - Disbursement, repayment tracking, EMI management
- ✅ **Collection Management** - Automated reminders, DPD tracking, collection workflow
- ✅ **Payment Processing** - Multiple payment modes, online gateway integration
- ✅ **Third-party Integrations** - CIBIL, Aadhaar, PAN verification, Payment gateways
- ✅ **Reports & Analytics** - Portfolio analysis, regulatory reports, dashboards
- ✅ **RBI Compliance** - Asset classification, NPA tracking, regulatory reporting
- ✅ **API-First Architecture** - RESTful APIs with comprehensive documentation

## 📋 Technology Stack

### Frontend
- **Framework**: React 18.x + Next.js 14.x
- **Language**: TypeScript
- **Styling**: TailwindCSS
- **State Management**: Redux Toolkit

### Backend
- **Runtime**: Python 3.11+
- **Framework**: FastAPI
- **Database**: PostgreSQL 16.x
- **Cache**: Redis 7.x
- **Message Queue**: Apache Kafka
- **Search**: Elasticsearch 8.x

### Infrastructure
- **Containerization**: Docker & Docker Compose
- **Orchestration**: Kubernetes
- **API Gateway**: Nginx
- **Cloud**: AWS / Azure (compatible)
- **Monitoring**: Prometheus + Grafana
- **Logging**: ELK Stack

## 🚦 Quick Start

### Prerequisites

- Docker 24.x+ and Docker Compose
- Git
- 8GB RAM minimum
- 20GB free disk space

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/warryworks/lms.git
cd lms

# 2. Setup environment variables
cp backend/.env.example backend/.env
# Edit backend/.env with your configuration

# 3. Start all services
docker-compose up -d

# 4. Initialize database
docker-compose exec backend alembic upgrade head

# 5. Seed initial data
docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_seed_data.sql
```

### Access Application

- **Frontend**: http://localhost:3000
- **API Gateway**: http://localhost:80
- **API Documentation**: http://localhost/api/docs
- **Default Login**: admin@warryworks.com / Admin@123

## 📚 Documentation

Complete documentation is available in the `/docs` directory:

- **[Deployment Guide](./docs/deployment/DEPLOYMENT_GUIDE.md)** - Production deployment instructions
- **[Database Schema](./database/migrations/001_initial_schema.sql)** - Database design

## 🔌 API Endpoints (199+ Endpoints)

### Authentication
- `POST /api/v1/auth/login` - User login
- `POST /api/v1/auth/refresh` - Refresh token

### Customers
- `POST /api/v1/customers` - Create customer
- `GET /api/v1/customers` - List customers
- `GET /api/v1/customers/{id}/360` - Customer 360 view

### Loan Applications
- `POST /api/v1/loan-applications` - Create application
- `POST /api/v1/loan-applications/{id}/approve` - Approve application

### Loans
- `POST /api/v1/loans/disburse` - Disburse loan
- `GET /api/v1/loans/{id}/schedule` - Get repayment schedule

See API Documentation at http://localhost/api/docs for complete reference.

## 📦 Project Structure

```
warryworks-lms/
├── backend/                 # Python FastAPI backend
│   ├── app/
│   │   ├── api/            # API endpoints
│   │   ├── core/           # Core utilities
│   │   └── main.py         # Application entry point
│   ├── requirements.txt    # Python dependencies
│   └── Dockerfile          # Backend container image
├── frontend/               # Next.js frontend
│   └── Dockerfile          # Frontend container image
├── database/               # Database migrations and seeds
│   ├── migrations/         # SQL migration scripts
│   └── seeds/              # Initial data
├── infrastructure/         # Infrastructure as code
│   └── nginx/              # Nginx API Gateway config
├── docs/                   # Project documentation
├── docker-compose.yml      # Docker Compose configuration
└── README.md               # This file
```

## 🚀 Deployment

### Development

```bash
docker-compose up -d
```

### Production

See [Deployment Guide](./docs/deployment/DEPLOYMENT_GUIDE.md) for detailed instructions.

## 📞 Support

For issues, questions, or support:

- **Email**: support@warryworks.com
- **Issues**: GitHub Issues

---

**Made with ❤️ by WarryWorks Technology Team**