# Developer Guide - WarryWorks LMS

## 🚀 Quick Setup

```bash
# 1. Validate setup
./scripts/validate.sh

# 2. Quick start (builds and starts everything)
make quickstart

# 3. Access the application
open http://localhost:3000  # Frontend
open http://localhost/api/docs  # API Docs
```

## 📂 Project Structure

```
warryworks-lms/
├── backend/                    # Python FastAPI backend
│   ├── app/
│   │   ├── api/v1/endpoints/  # API route handlers
│   │   ├── core/              # Core utilities (config, security, db)
│   │   ├── schemas/           # Pydantic models for validation
│   │   └── main.py            # FastAPI application
│   ├── tests/                 # Pytest test suite
│   │   ├── conftest.py        # Test configuration
│   │   └── test_*.py          # Test files
│   ├── requirements.txt       # Python dependencies
│   ├── Dockerfile             # Backend container
│   └── pytest.ini             # Pytest configuration
├── frontend/                   # Next.js React frontend
│   ├── src/
│   │   ├── app/               # Next.js app directory
│   │   ├── components/        # React components
│   │   ├── hooks/             # Custom React hooks
│   │   ├── lib/               # Utilities (API client)
│   │   └── types/             # TypeScript types
│   ├── package.json           # Node dependencies
│   ├── next.config.js         # Next.js configuration
│   ├── tailwind.config.js     # Tailwind CSS config
│   └── Dockerfile             # Frontend container
├── database/
│   ├── migrations/            # SQL migration scripts
│   └── seeds/                 # Initial/test data
├── infrastructure/
│   ├── nginx/                 # API Gateway config
│   └── k8s/                   # Kubernetes manifests (TBD)
├── docs/                       # Documentation
├── scripts/                    # Utility scripts
├── Makefile                    # Development commands
└── docker-compose.yml          # Local development setup
```

## 🛠️ Development Workflow

### Backend Development

```bash
# Start development environment
make up

# Watch backend logs
make logs-backend

# Run tests
make test

# Run tests with coverage
make test-coverage

# Access backend shell
make backend-shell

# Format code
make format-backend

# Lint code
make lint-backend
```

### Frontend Development

```bash
# Install dependencies
make frontend-install

# Watch frontend logs
make logs-frontend

# Access frontend shell
make frontend-shell

# Lint code
make lint-frontend
```

### Database

```bash
# Initialize database
make db-init

# Open database shell
make db-shell

# Backup database
make db-backup

# Restore database
make db-restore FILE=backup.sql
```

## 📝 Coding Standards

### Backend (Python)

- **Style**: PEP 8 (enforced by `black` and `flake8`)
- **Type Hints**: Required for all functions
- **Docstrings**: Required for all public functions/classes
- **Imports**: Organized with `isort`

```python
from fastapi import APIRouter, Depends
from typing import Optional

router = APIRouter()

async def get_user(
    user_id: str,
    db: AsyncSession = Depends(get_db)
) -> Optional[User]:
    """
    Fetch user by ID.

    Args:
        user_id: UUID string of the user
        db: Database session

    Returns:
        User object or None if not found
    """
    # Implementation
    pass
```

### Frontend (TypeScript/React)

- **Style**: ESLint + Prettier
- **Components**: Functional components with hooks
- **Types**: Explicit TypeScript types
- **File naming**: camelCase for files, PascalCase for components

```typescript
// Good
interface UserProps {
  userId: string;
  onUpdate?: (user: User) => void;
}

export function UserProfile({ userId, onUpdate }: UserProps) {
  // Implementation
}
```

## 🧪 Testing

### Backend Tests

```bash
# Run all tests
pytest

# Run specific test file
pytest tests/test_auth.py

# Run with coverage
pytest --cov=app --cov-report=html

# Run only unit tests
pytest -m unit

# Run only integration tests
pytest -m integration
```

### Writing Tests

```python
import pytest
from fastapi.testclient import TestClient

class TestCustomers:
    def test_create_customer(self, client: TestClient, auth_headers: dict):
        """Test customer creation"""
        response = client.post(
            "/api/v1/customers",
            headers=auth_headers,
            json={
                "first_name": "John",
                "last_name": "Doe",
                "phone": "9876543210",
                "email": "john@example.com",
                "date_of_birth": "1990-01-01",
                "gender": "male"
            }
        )

        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True
```

## 🔐 Environment Variables

### Backend (.env)

```bash
# Required
DATABASE_URL=postgresql+asyncpg://user:pass@localhost:5432/db
SECRET_KEY=your-secret-key-min-32-chars
REDIS_URL=redis://localhost:6379/0

# Optional (for full functionality)
AWS_ACCESS_KEY_ID=your_aws_key
RAZORPAY_KEY_ID=your_razorpay_key
CIBIL_API_KEY=your_cibil_key
```

### Frontend (.env.local)

```bash
NEXT_PUBLIC_API_URL=http://localhost/api/v1
NEXT_PUBLIC_APP_NAME=WarryWorks LMS
```

## 🐛 Debugging

### Backend Debugging

```bash
# Add to code
import pdb; pdb.set_trace()

# Or use rich debugger
from rich import print
print(data)  # Pretty prints with syntax highlighting

# View SQL queries
# In backend/.env, set:
DEBUG=True  # This enables SQL echo
```

### Frontend Debugging

```typescript
// Browser console
console.log('Debug:', data);
console.table(arrayData);

// React DevTools
// Install browser extension for component inspection
```

## 📊 API Development

### Adding New Endpoint

1. **Create schema** in `backend/app/schemas/`

```python
class ProductCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    price: Decimal = Field(..., gt=0)
```

2. **Create endpoint** in `backend/app/api/v1/endpoints/products.py`

```python
@router.post("/", response_model=SuccessResponse)
async def create_product(
    product: ProductCreate,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    # Implementation
    return {"success": True, "data": {...}}
```

3. **Add to router** in `backend/app/api/v1/router.py`

```python
from app.api.v1.endpoints import products

api_router.include_router(
    products.router,
    prefix="/products",
    tags=["Products"]
)
```

4. **Write tests** in `backend/tests/test_products.py`

5. **Update API client** in `frontend/src/lib/api-client.ts`

```typescript
export const productApi = {
  create: (data: any) =>
    apiClient.post<ApiResponse>('/products', data),
};
```

## 🎨 Frontend Development

### Creating New Page

1. Create file in `frontend/src/app/[page]/page.tsx`

```typescript
'use client';

export default function CustomersPage() {
  return (
    <div className="container mx-auto p-6">
      <h1 className="text-2xl font-bold">Customers</h1>
      {/* Content */}
    </div>
  );
}
```

### Creating Reusable Component

```typescript
// frontend/src/components/Button.tsx
interface ButtonProps {
  onClick: () => void;
  children: React.ReactNode;
  variant?: 'primary' | 'secondary';
}

export function Button({ onClick, children, variant = 'primary' }: ButtonProps) {
  return (
    <button
      onClick={onClick}
      className={`btn-${variant}`}
    >
      {children}
    </button>
  );
}
```

## 🚢 Deployment

### Production Checklist

- [ ] Change all default passwords
- [ ] Set strong SECRET_KEY
- [ ] Configure production DATABASE_URL
- [ ] Enable SSL/TLS
- [ ] Configure CORS properly
- [ ] Set up monitoring (Sentry)
- [ ] Configure backup strategy
- [ ] Review security headers
- [ ] Enable rate limiting
- [ ] Test disaster recovery

### Docker Build

```bash
# Build production images
docker build -t warryworks/lms-backend:1.0.0 ./backend
docker build -t warryworks/lms-frontend:1.0.0 ./frontend

# Push to registry
docker push warryworks/lms-backend:1.0.0
docker push warryworks/lms-frontend:1.0.0
```

## 📚 Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Next.js Documentation](https://nextjs.org/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Tailwind CSS](https://tailwindcss.com/docs)
- [Docker Documentation](https://docs.docker.com/)

## 🤝 Contributing

1. Create feature branch: `git checkout -b feature/amazing-feature`
2. Make changes and test: `make test`
3. Format code: `make format-backend`
4. Commit: `git commit -m "Add amazing feature"`
5. Push: `git push origin feature/amazing-feature`
6. Create Pull Request

## ❓ Common Issues

### Port Already in Use

```bash
# Find process using port
sudo lsof -i :8000

# Kill process
kill -9 <PID>
```

### Database Connection Failed

```bash
# Check if PostgreSQL is running
make status

# Restart database
docker-compose restart postgres

# View logs
docker-compose logs postgres
```

### Frontend Build Failed

```bash
# Clear Next.js cache
rm -rf frontend/.next
rm -rf frontend/node_modules

# Reinstall
make frontend-install
```

## 📞 Getting Help

- Check existing [Issues](https://github.com/warryworks/lms/issues)
- Read the [Documentation](./docs/)
- Contact: support@warryworks.com
