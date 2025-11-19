# WarryWorks LMS - Deployment Guide

## Quick Start (Development)

### Prerequisites

- Docker 24.x+ and Docker Compose
- Git
- 8GB RAM minimum
- 20GB free disk space

### 1. Clone Repository

```bash
git clone https://github.com/warryworks/lms.git
cd lms
```

### 2. Environment Setup

```bash
# Backend
cp backend/.env.example backend/.env
# Edit backend/.env with your configuration

# Frontend (create if needed)
cp frontend/.env.example frontend/.env
```

### 3. Start Services

```bash
# Start core services (Postgres, Redis, Backend, Frontend, Nginx)
docker-compose up -d

# Or start with full stack (includes Kafka, Elasticsearch)
docker-compose --profile full up -d

# For development with management UIs
docker-compose --profile dev up -d
```

### 4. Initialize Database

```bash
# Run database migrations
docker-compose exec backend alembic upgrade head

# Seed initial data
docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_seed_data.sql
```

### 5. Access Application

- **Frontend**: http://localhost:3000
- **API Gateway**: http://localhost:80
- **API Docs**: http://localhost/api/docs
- **pgAdmin**: http://localhost:5050 (with --profile dev)
- **Redis Commander**: http://localhost:8081 (with --profile dev)

### Default Credentials

- **Admin Login**: admin@warryworks.com / Admin@123
- **pgAdmin**: admin@warryworks.com / admin_password_change_in_prod

---

## Production Deployment

### Architecture Overview

```
Internet
    ↓
[Load Balancer / CloudFront]
    ↓
[Nginx API Gateway] ← SSL Termination
    ↓
├─→ [Frontend - Next.js] (Auto-scaled)
└─→ [Backend API - FastAPI] (Auto-scaled)
        ↓
    ├─→ [PostgreSQL RDS] (Multi-AZ)
    ├─→ [Redis Cluster]
    ├─→ [S3] (Document Storage)
    └─→ [Kafka] (Event Streaming)
```

### Deployment Options

#### Option 1: AWS ECS/EKS (Recommended)

**Services Required:**
- ECS/EKS for container orchestration
- RDS PostgreSQL (Multi-AZ, 16.x)
- ElastiCache Redis (Cluster mode)
- S3 for document storage
- Application Load Balancer
- CloudFront CDN
- Route 53 for DNS
- AWS Certificate Manager for SSL
- CloudWatch for monitoring
- AWS Secrets Manager for secrets

**Estimated Monthly Cost:** $500-$1500 (depends on scale)

#### Option 2: Azure AKS

**Services Required:**
- AKS for Kubernetes
- Azure Database for PostgreSQL
- Azure Cache for Redis
- Azure Blob Storage
- Application Gateway
- Azure CDN
- Azure Key Vault
- Azure Monitor

**Estimated Monthly Cost:** $600-$1800

#### Option 3: Self-Hosted on VPS

**Requirements:**
- 2-4 VPS instances (4 vCPU, 16GB RAM each)
- Managed PostgreSQL (DigitalOcean, Linode)
- Managed Redis
- Object storage
- Load balancer

**Estimated Monthly Cost:** $200-$600

---

## Infrastructure Setup (Kubernetes)

### 1. Build and Push Images

```bash
# Backend
docker build -t warryworks/lms-backend:1.0.0 ./backend
docker push warryworks/lms-backend:1.0.0

# Frontend
docker build -t warryworks/lms-frontend:1.0.0 ./frontend
docker push warryworks/lms-frontend:1.0.0
```

### 2. Deploy to Kubernetes

```bash
# Apply configurations
kubectl apply -f infrastructure/k8s/namespace.yaml
kubectl apply -f infrastructure/k8s/secrets.yaml
kubectl apply -f infrastructure/k8s/configmaps.yaml
kubectl apply -f infrastructure/k8s/backend-deployment.yaml
kubectl apply -f infrastructure/k8s/frontend-deployment.yaml
kubectl apply -f infrastructure/k8s/ingress.yaml
```

### 3. Database Migration

```bash
# Run migrations as a Kubernetes Job
kubectl apply -f infrastructure/k8s/migration-job.yaml
```

---

## Database Setup (Production)

### PostgreSQL Configuration

```sql
-- Recommended settings for production
ALTER SYSTEM SET max_connections = 200;
ALTER SYSTEM SET shared_buffers = '4GB';
ALTER SYSTEM SET effective_cache_size = '12GB';
ALTER SYSTEM SET maintenance_work_mem = '1GB';
ALTER SYSTEM SET checkpoint_completion_target = 0.9;
ALTER SYSTEM SET wal_buffers = '16MB';
ALTER SYSTEM SET default_statistics_target = 100;
ALTER SYSTEM SET random_page_cost = 1.1;
ALTER SYSTEM SET effective_io_concurrency = 200;
ALTER SYSTEM SET work_mem = '20MB';
ALTER SYSTEM SET min_wal_size = '1GB';
ALTER SYSTEM SET max_wal_size = '4GB';

-- Reload configuration
SELECT pg_reload_conf();
```

### Backup Strategy

```bash
# Daily full backup
0 2 * * * pg_dump -U postgres warryworks_lms | gzip > /backups/lms_$(date +\%Y\%m\%d).sql.gz

# Hourly incremental backup (WAL archiving)
# Configure in postgresql.conf:
# archive_mode = on
# archive_command = 'cp %p /archive/%f'
```

---

## Security Checklist

### Pre-Production

- [ ] Change all default passwords
- [ ] Configure SSL/TLS certificates
- [ ] Set up WAF (Web Application Firewall)
- [ ] Enable DDoS protection
- [ ] Configure security groups/firewall rules
- [ ] Set up VPN for database access
- [ ] Enable encryption at rest
- [ ] Configure secrets management (Vault/AWS Secrets)
- [ ] Set up audit logging
- [ ] Implement rate limiting
- [ ] Configure CORS properly
- [ ] Enable API authentication
- [ ] Set up MFA for admin users
- [ ] Perform security audit/penetration testing

### Environment Variables to Change

```bash
# CRITICAL - Change these in production
SECRET_KEY=<generate-random-64-char-string>
POSTGRES_PASSWORD=<strong-password>
REDIS_PASSWORD=<strong-password>
JWT_SECRET=<generate-random-64-char-string>
```

---

## Monitoring & Logging

### Prometheus Metrics

```yaml
# Key metrics to monitor
- API request rate and latency (P50, P95, P99)
- Database connection pool usage
- Redis cache hit rate
- Error rate by endpoint
- Active loan count
- Payment processing rate
- Collection efficiency
```

### Grafana Dashboards

Import pre-built dashboards:
- Application metrics
- Database performance
- Infrastructure health
- Business KPIs

### Log Aggregation (ELK Stack)

```bash
# Filebeat configuration for log shipping
filebeat.inputs:
  - type: container
    paths:
      - '/var/lib/docker/containers/*/*.log'

output.elasticsearch:
  hosts: ["elasticsearch:9200"]
```

---

## Scaling Guidelines

### Horizontal Scaling

```yaml
# Backend API
replicas: 3-10 (based on load)
resources:
  requests:
    memory: "512Mi"
    cpu: "500m"
  limits:
    memory: "2Gi"
    cpu: "2000m"

# Auto-scaling
minReplicas: 3
maxReplicas: 10
targetCPUUtilizationPercentage: 70
```

### Database Scaling

- **Vertical**: Scale RDS instance size
- **Horizontal**: Read replicas for read-heavy queries
- **Caching**: Redis for frequently accessed data
- **Partitioning**: Partition large tables by date/customer

---

## Backup & Disaster Recovery

### Backup Schedule

- **Database**: Full backup daily, WAL archiving every 15 minutes
- **Documents**: S3 with versioning and cross-region replication
- **Configuration**: Version-controlled in Git
- **Retention**: Daily (30 days), Weekly (90 days), Monthly (1 year)

### Recovery Procedures

1. **Database Recovery**
   ```bash
   # Restore from backup
   gunzip < backup.sql.gz | psql -U postgres warryworks_lms

   # Point-in-time recovery using WAL
   # Configure recovery.conf and start PostgreSQL
   ```

2. **Application Recovery**
   - Deploy from last known good Docker image
   - Rollback Kubernetes deployment if needed
   - Switch to backup region if primary is down

### RTO/RPO Targets

- **RTO**: 4 hours (Maximum downtime)
- **RPO**: 1 hour (Maximum data loss)

---

## Performance Optimization

### Database Optimization

```sql
-- Create indexes for frequent queries
CREATE INDEX CONCURRENTLY idx_loans_customer_status
ON TBL_Loans(customer_id, loan_status)
WHERE loan_status IN ('active', 'overdue');

CREATE INDEX CONCURRENTLY idx_payments_date_status
ON TBL_Payments(payment_date, payment_status);

-- Analyze query performance
EXPLAIN ANALYZE SELECT ...;

-- Update statistics
ANALYZE TBL_Loans;
```

### Caching Strategy

```python
# Redis caching for frequent queries
@cache(expire=300)  # 5 minutes
def get_customer_details(customer_id):
    ...

# Cache invalidation on updates
def update_customer(customer_id, data):
    update_database(customer_id, data)
    cache.delete(f"customer:{customer_id}")
```

### CDN Configuration

- Static assets: Cache for 1 year
- API responses: No caching
- Images/documents: Cache for 30 days

---

## Troubleshooting

### Common Issues

**Issue: Database connection pool exhausted**
```bash
# Check connections
docker-compose exec postgres psql -U postgres -c "SELECT count(*) FROM pg_stat_activity;"

# Increase pool size in backend/.env
DATABASE_POOL_SIZE=50
```

**Issue: High memory usage**
```bash
# Check container stats
docker stats

# Restart service
docker-compose restart backend
```

**Issue: Slow API response**
```bash
# Check logs
docker-compose logs backend --tail=100

# Monitor database queries
docker-compose exec postgres psql -U postgres -c "SELECT pid, query_start, state, query FROM pg_stat_activity WHERE state != 'idle';"
```

---

## Maintenance Tasks

### Daily
- Monitor error logs
- Check system health metrics
- Review failed payment transactions

### Weekly
- Analyze slow queries
- Review API performance
- Check backup integrity
- Security log review

### Monthly
- Database vacuum and analyze
- Review and rotate logs
- Update dependencies
- Security patch updates
- Capacity planning review

---

## Support & Escalation

**Level 1**: Application errors, performance issues
- Check logs and metrics
- Restart affected services
- Contact: devops@warryworks.com

**Level 2**: Database issues, infrastructure problems
- Database recovery
- Infrastructure scaling
- Contact: infra@warryworks.com

**Level 3**: Security incidents, data loss
- Activate DR plan
- Notify management
- Contact: security@warryworks.com

---

## Compliance & Auditing

### RBI Compliance
- Maintain audit logs for 5+ years
- Generate regulatory reports (NBS-1, NBS-2)
- Ensure data residency (India)
- Implement data retention policies

### Data Privacy
- PII encryption at rest and in transit
- Data masking in non-production
- Access control and monitoring
- GDPR compliance (if applicable)

---

For questions or support, contact: support@warryworks.com
